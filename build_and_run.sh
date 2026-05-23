#!/usr/bin/env bash

set -ex

SCONE_VERSION="$(curl -fsSL https://raw.githubusercontent.com/scontain/scone/refs/heads/main/stable.txt | tr -d '[:space:]')"
if [[ ! "$SCONE_VERSION" =~ ^[0-9]+[.][0-9]+[.][0-9]+([-.][[:alnum:]_.]+)?$ ]]; then
    echo "Invalid SCONE stable version: '$SCONE_VERSION'" >&2
    exit 1
fi

docker build --build-arg "SCONE_VERSION=$SCONE_VERSION" -t caddy .
docker pull registry.scontain.com/sconecuratedimages/sconecli:alpine
docker pull registry.scontain.com/sconecuratedimages/services:cas.preprovisioned
docker compose up -d --pull=never
docker wait $(docker compose ps -q test) 2> /dev/null || true
docker compose logs
docker compose down
