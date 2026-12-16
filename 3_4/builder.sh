#!/bin/sh
set -eu

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <github-owner/repo> <docker-user/image>" >&2
  exit 1
fi

: "${DOCKER_USER:?Set DOCKER_USER}"
: "${DOCKER_PWD:?Set DOCKER_PWD}"

work=$(mktemp -d)

trap 'rm -rf "$work"' 0

git clone --depth 1 "https://github.com/$1.git" "$work/repo"

docker build -t "$2" "$work/repo"

printf '%s\n' "$DOCKER_PWD" | docker login --username "$DOCKER_USER" --password-stdin

docker push "$2"
