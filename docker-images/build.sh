#!/usr/bin/env bash
# The lab setup from the README in one script: a local registry on port 5052, a BuildKit builder of its own,
# and the five images built and pushed. Run it from this folder. Needs Docker with Buildx, curl and internet once.
set -euo pipefail
cd "$(dirname "$0")"

docker run -d --name ck-dk2-registry -p 127.0.0.1:5052:5000 registry:3.1.2
docker buildx imagetools create -t localhost:5052/alpine:3.21 alpine:3.21.10

docker network create ck-dk2-net
docker network connect ck-dk2-net ck-dk2-registry
docker buildx create --name ck-dk2-builder --driver docker-container \
  --driver-opt network=ck-dk2-net --buildkitd-config buildkitd.toml

build() {
  name=$1; dir=$2; shift 2
  docker buildx build -q --builder ck-dk2-builder --provenance=false --sbom=false "$@" \
    --build-context localhost:5052/alpine:3.21=docker-image://ck-dk2-registry:5000/alpine:3.21 \
    --build-context localhost:5052/shop/base:1.0=docker-image://ck-dk2-registry:5000/shop/base:1.0 \
    --output "type=image,name=ck-dk2-registry:5000/$name,push=true" "$dir"
}
build shop/base:1.0 shop/base --build-arg BUILD_ID="$(date +%s)"
build shop/worker:1.0 shop/worker
build shop/mailer:1.0 shop/mailer
build shop/fat:1.0 fat/v1
build shop/fat:2.0 fat/v2
curl -s localhost:5052/v2/_catalog; echo
