#!/usr/bin/env bash
# Source images/*.sh and emit GHA matrix JSON on GITHUB_OUTPUT (and stdout).
# Env: IMAGE (optional name filter), REF_OVERRIDE, TAG_LATEST (true/false), OWNER
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

IMAGE_FILTER=${IMAGE-}
REF_OVERRIDE=${REF_OVERRIDE-}
TAG_LATEST=${TAG_LATEST:-true}
OWNER=$(printf '%s' "${OWNER:-${GITHUB_REPOSITORY_OWNER:-local}}" | tr '[:upper:]' '[:lower:]')

runner_for() {
    case "$1" in
        linux/amd64) printf '%s\n' ubuntu-24.04 ;;
        linux/arm64) printf '%s\n' ubuntu-24.04-arm ;;
        *)
            printf 'unknown platform: %s\n' "$1" >&2
            return 1
            ;;
    esac
}

reset_project() {
    unset PROJECT_NAME PROJECT_GIT PROJECT_REF PROJECT_DOCKER PROJECT_CONTEXT
    unset PROJECT_PLATFORMS PROJECT_TIMEOUT_MINUTES PROJECT_LATEST PROJECT_BUILD_ARGS
    unset PROJECT_KIND PROJECT_BASE PROJECT_OVERLAY_URL_TEMPLATE
    unset PROJECT_OVERLAY_SHA256_AMD64 PROJECT_OVERLAY_SHA256_ARM64
    unset PROJECT_KUBECTL_URL_TEMPLATE
    unset PROJECT_KUBECTL_SHA256_AMD64 PROJECT_KUBECTL_SHA256_ARM64
}

build_json='[]'
merge_json='[]'
matched=0

shopt -s nullglob
files=("$ROOT"/images/*.sh)
if ((${#files[@]} == 0)); then
    printf 'no images/*.sh\n' >&2
    exit 1
fi

for f in "${files[@]}"; do
    reset_project
    # shellcheck source=/dev/null
    source "$f"

    : "${PROJECT_NAME:?$f: PROJECT_NAME is required}"
    PROJECT_KIND=${PROJECT_KIND:-rebuild}

    base=$(basename "$f" .sh)
    if [[ -n "$IMAGE_FILTER" && "$PROJECT_NAME" != "$IMAGE_FILTER" && "$base" != "$IMAGE_FILTER" ]]; then
        continue
    fi
    matched=1

    case "$PROJECT_KIND" in
        rebuild)
            : "${PROJECT_GIT:?$f: PROJECT_GIT is required}"
            : "${PROJECT_DOCKER:=Dockerfile}"
            : "${PROJECT_CONTEXT:=.}"
            ;;
        overlay)
            if [[ -n "$REF_OVERRIDE" ]]; then
                printf '%s: overlay images do not accept REF_OVERRIDE; bump pins in the image def\n' "$f" >&2
                exit 1
            fi
            : "${PROJECT_BASE:?$f: PROJECT_BASE is required}"
            : "${PROJECT_OVERLAY_URL_TEMPLATE:?$f: PROJECT_OVERLAY_URL_TEMPLATE is required}"
            : "${PROJECT_OVERLAY_SHA256_AMD64:?$f: PROJECT_OVERLAY_SHA256_AMD64 is required}"
            : "${PROJECT_OVERLAY_SHA256_ARM64:?$f: PROJECT_OVERLAY_SHA256_ARM64 is required}"
            : "${PROJECT_DOCKER:=Containerfile}"
            : "${PROJECT_CONTEXT:=images/${PROJECT_NAME}}"
            PROJECT_GIT=${PROJECT_GIT-}
            if [[ "$PROJECT_BASE" != *@sha256:* ]]; then
                printf '%s: PROJECT_BASE must be digest-pinned (@sha256:...)\n' "$f" >&2
                exit 1
            fi
            if [[ "$PROJECT_OVERLAY_URL_TEMPLATE" != *__PAIR__* ]]; then
                printf '%s: PROJECT_OVERLAY_URL_TEMPLATE must contain __PAIR__\n' "$f" >&2
                exit 1
            fi
            if [[ -n "${PROJECT_KUBECTL_URL_TEMPLATE-}" ]]; then
                if [[ "$PROJECT_KUBECTL_URL_TEMPLATE" != *__PAIR__* ]]; then
                    printf '%s: PROJECT_KUBECTL_URL_TEMPLATE must contain __PAIR__\n' "$f" >&2
                    exit 1
                fi
                : "${PROJECT_KUBECTL_SHA256_AMD64:?$f: PROJECT_KUBECTL_SHA256_AMD64 is required}"
                : "${PROJECT_KUBECTL_SHA256_ARM64:?$f: PROJECT_KUBECTL_SHA256_ARM64 is required}"
            fi
            ;;
        *)
            printf '%s: unknown PROJECT_KIND=%s (rebuild or overlay)\n' "$f" "$PROJECT_KIND" >&2
            exit 1
            ;;
    esac

    : "${PROJECT_REF:?$f: PROJECT_REF is required}"
    : "${PROJECT_PLATFORMS:?$f: PROJECT_PLATFORMS is required}"
    : "${PROJECT_TIMEOUT_MINUTES:=120}"
    : "${PROJECT_LATEST:=true}"
    : "${PROJECT_BUILD_ARGS:=}"

    ref=$PROJECT_REF
    [[ -n "$REF_OVERRIDE" ]] && ref=$REF_OVERRIDE

    image="ghcr.io/${OWNER}/${PROJECT_NAME}"
    want_latest=false
    if [[ "$TAG_LATEST" == true && "$PROJECT_LATEST" == true ]]; then
        want_latest=true
    fi

    merge_json=$(
        jq -c \
            --arg name "$PROJECT_NAME" \
            --arg kind "$PROJECT_KIND" \
            --arg git "${PROJECT_GIT-}" \
            --arg ref "$ref" \
            --arg image "$image" \
            --arg tag "$ref" \
            --argjson latest "$want_latest" \
            '. + [{name:$name, kind:$kind, git:$git, ref:$ref, image:$image, tag:$tag, latest:$latest}]' \
            <<<"$merge_json"
    )

    # shellcheck disable=SC2086
    for plat in $PROJECT_PLATFORMS; do
        runner=$(runner_for "$plat")
        pair=${plat//\//-}
        arch_pair=${plat##*/}
        overlay_url=""
        overlay_sha256=""
        kubectl_url=""
        kubectl_sha256=""
        if [[ "$PROJECT_KIND" == overlay ]]; then
            overlay_url=${PROJECT_OVERLAY_URL_TEMPLATE//__PAIR__/${arch_pair}}
            case "$arch_pair" in
                amd64) overlay_sha256=$PROJECT_OVERLAY_SHA256_AMD64 ;;
                arm64) overlay_sha256=$PROJECT_OVERLAY_SHA256_ARM64 ;;
                *)
                    printf '%s: no overlay sha256 for platform %s\n' "$f" "$plat" >&2
                    exit 1
                    ;;
            esac
            if [[ -n "${PROJECT_KUBECTL_URL_TEMPLATE-}" ]]; then
                kubectl_url=${PROJECT_KUBECTL_URL_TEMPLATE//__PAIR__/${arch_pair}}
                case "$arch_pair" in
                    amd64) kubectl_sha256=$PROJECT_KUBECTL_SHA256_AMD64 ;;
                    arm64) kubectl_sha256=$PROJECT_KUBECTL_SHA256_ARM64 ;;
                    *)
                        printf '%s: no kubectl sha256 for platform %s\n' "$f" "$plat" >&2
                        exit 1
                        ;;
                esac
            fi
        fi
        build_json=$(
            jq -c \
                --arg name "$PROJECT_NAME" \
                --arg kind "$PROJECT_KIND" \
                --arg git "${PROJECT_GIT-}" \
                --arg ref "$ref" \
                --arg dockerfile "$PROJECT_DOCKER" \
                --arg context "$PROJECT_CONTEXT" \
                --arg platform "$plat" \
                --arg platform_pair "$pair" \
                --arg runner "$runner" \
                --argjson timeout_minutes "$PROJECT_TIMEOUT_MINUTES" \
                --arg build_args "$PROJECT_BUILD_ARGS" \
                --arg image "$image" \
                --arg tag "$ref" \
                --arg base "${PROJECT_BASE-}" \
                --arg overlay_url "$overlay_url" \
                --arg overlay_sha256 "$overlay_sha256" \
                --arg kubectl_url "$kubectl_url" \
                --arg kubectl_sha256 "$kubectl_sha256" \
                '. + [{name:$name, kind:$kind, git:$git, ref:$ref, dockerfile:$dockerfile, context:$context, platform:$platform, platform_pair:$platform_pair, runner:$runner, timeout_minutes:$timeout_minutes, build_args:$build_args, image:$image, tag:$tag, base:$base, overlay_url:$overlay_url, overlay_sha256:$overlay_sha256, kubectl_url:$kubectl_url, kubectl_sha256:$kubectl_sha256}]' \
                <<<"$build_json"
        )
    done
done

if ((matched == 0)); then
    printf 'no matching images (IMAGE=%s)\n' "$IMAGE_FILTER" >&2
    exit 1
fi

if [[ -n "${GITHUB_OUTPUT-}" ]]; then
    {
        printf 'build<<EOF\n%s\nEOF\n' "$build_json"
        printf 'merge<<EOF\n%s\nEOF\n' "$merge_json"
    } >>"$GITHUB_OUTPUT"
fi

printf 'build=%s\n' "$build_json"
printf 'merge=%s\n' "$merge_json"
