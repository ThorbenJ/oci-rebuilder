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
    : "${PROJECT_GIT:?$f: PROJECT_GIT is required}"
    : "${PROJECT_REF:?$f: PROJECT_REF is required}"
    : "${PROJECT_PLATFORMS:?$f: PROJECT_PLATFORMS is required}"
    : "${PROJECT_DOCKER:=Dockerfile}"
    : "${PROJECT_CONTEXT:=.}"
    : "${PROJECT_TIMEOUT_MINUTES:=120}"
    : "${PROJECT_LATEST:=true}"
    : "${PROJECT_BUILD_ARGS:=}"

    base=$(basename "$f" .sh)
    if [[ -n "$IMAGE_FILTER" && "$PROJECT_NAME" != "$IMAGE_FILTER" && "$base" != "$IMAGE_FILTER" ]]; then
        continue
    fi
    matched=1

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
            --arg git "$PROJECT_GIT" \
            --arg ref "$ref" \
            --arg image "$image" \
            --arg tag "$ref" \
            --argjson latest "$want_latest" \
            '. + [{name:$name, git:$git, ref:$ref, image:$image, tag:$tag, latest:$latest}]' \
            <<<"$merge_json"
    )

    # shellcheck disable=SC2086
    for plat in $PROJECT_PLATFORMS; do
        runner=$(runner_for "$plat")
        pair=${plat//\//-}
        build_json=$(
            jq -c \
                --arg name "$PROJECT_NAME" \
                --arg git "$PROJECT_GIT" \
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
                '. + [{name:$name, git:$git, ref:$ref, dockerfile:$dockerfile, context:$context, platform:$platform, platform_pair:$platform_pair, runner:$runner, timeout_minutes:$timeout_minutes, build_args:$build_args, image:$image, tag:$tag}]' \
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
