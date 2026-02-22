#!/bin/bash
set -eux

# get current script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "${SCRIPT_DIR}/.." # root of git directory

pwd

SRC_DIR="src"
DOTNET_VERSION="10.0"
DEBIAN_VERSION="trixie"
UBUNTU_VERSION="noble"
ARCHITECTURE="amd64"

function update-image()
{
    local imgName="$1"; shift
    local ubuntuPath="${SRC_DIR}/${imgName}/${DOTNET_VERSION}/${UBUNTU_VERSION}/${ARCHITECTURE}"
    local debianPath="${SRC_DIR}/${imgName}/${DOTNET_VERSION}/${DEBIAN_VERSION}/${ARCHITECTURE}"

    cp  "${ubuntuPath}/Dockerfile" "${debianPath}/Dockerfile"
    git apply --verbose "${debianPath}/Dockerfile.patch"
    podman build --pull "${debianPath}" \
           --tag "dotnet/${imgName}:${DOTNET_VERSION}.3-${DEBIAN_VERSION}-${ARCHITECTURE}" \
           --tag "dotnet/${imgName}:${DOTNET_VERSION}.3-${DEBIAN_VERSION}" \
           --tag "dotnet/${imgName}:${DOTNET_VERSION}.3" \
           --tag "dotnet/${imgName}:${DOTNET_VERSION}" \
           --tag "dotnet/${imgName}:10" \
           --tag "dotnet/${imgName}:latest"
}

update-image "runtime-deps"
update-image "runtime"
update-image "aspnet"
update-image "sdk"
