# vaultwarden — debian-slim rebuild with S3, without the AWS SDK credential chain
PROJECT_NAME=vaultwarden
PROJECT_GIT=https://github.com/dani-garcia/vaultwarden.git
PROJECT_REF=1.38.0
PROJECT_DOCKER=docker/Dockerfile.debian
PROJECT_CONTEXT=.
PROJECT_PLATFORMS="linux/amd64 linux/arm64"
PROJECT_TIMEOUT_MINUTES=120
PROJECT_LATEST=true
PROJECT_BUILD_ARGS="DB=sqlite,mysql,postgresql,s3
VW_VERSION=1.38.0"
