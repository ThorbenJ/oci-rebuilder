# kanidm-admin — arm64 rebuild of https://github.com/zyrakq/kanidm-admin
# Production feature set (customization, no testcontainer crates).
PROJECT_NAME=kanidm-admin
PROJECT_GIT=https://github.com/zyrakq/kanidm-admin.git
PROJECT_REF=v1.0.1
PROJECT_DOCKER=Dockerfile
PROJECT_CONTEXT=.
PROJECT_PLATFORMS="linux/arm64"
PROJECT_TIMEOUT_MINUTES=120
PROJECT_LATEST=true
PROJECT_BUILD_ARGS="CARGO_BUILD_FLAGS=--no-default-features --features customization"
