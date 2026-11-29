#!/usr/bin/env bash
set -euo pipefail

sudo cloud-init status --wait
sudo dnf install -y docker
sudo systemctl enable --now docker

IMAGE="nicholasjackson/fake-service:v0.26.2"
sudo docker pull "$IMAGE"

sudo docker run -d \
  --name fake-service \
  --restart always \
  --pull never \
  -p "${SERVICE_PORT}:9090" \
  -e "NAME=${SERVICE_NAME}" \
  -e "LISTEN_ADDR=0.0.0.0:9090" \
  "$IMAGE"

curl -fsS --retry 12 --retry-connrefused --retry-delay 2 \
  "http://127.0.0.1:${SERVICE_PORT}/"
