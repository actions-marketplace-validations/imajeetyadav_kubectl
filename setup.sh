#!/usr/bin/env bash

set -euo pipefail

# Determine Version
if [ "${VERSION:-latest}" == "latest" ]; then
    VERSION=$(curl --silent --fail https://storage.googleapis.com/kubernetes-release/release/stable.txt)
fi

# Determine OS and Architecture
OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

case "${ARCH}" in
    x86_64) ARCH="amd64" ;;
    aarch64|arm64) ARCH="arm64" ;;
    *) echo "Unsupported architecture: ${ARCH}"; exit 1 ;;
esac

BINARY="kubectl"
if [ "${OS}" == "darwin" ]; then
    OS="darwin"
elif [ "${OS}" == "linux" ]; then
    OS="linux"
elif [[ "${OS}" == "mingw"* ]] || [[ "${OS}" == "msys"* ]]; then
    OS="windows"
    BINARY="kubectl.exe"
else
    echo "Unsupported OS: ${OS}"
    exit 1
fi

echo "Downloading kubectl ${VERSION} for ${OS}/${ARCH}..."

DOWNLOAD_URL="https://storage.googleapis.com/kubernetes-release/release/${VERSION}/bin/${OS}/${ARCH}/${BINARY}"

# Create a tool directory
INSTALL_DIR="${HOME}/.kubectl-action"
mkdir -p "${INSTALL_DIR}"

curl --retry 3 --fail --location "${DOWNLOAD_URL}" --output "${INSTALL_DIR}/${BINARY}"

chmod +x "${INSTALL_DIR}/${BINARY}"

# Add to GITHUB_PATH if running in GitHub Actions
if [ -n "${GITHUB_PATH:-}" ]; then
    echo "${INSTALL_DIR}" >> "${GITHUB_PATH}"
    echo "Successfully installed kubectl to ${INSTALL_DIR} and added to PATH"
else
    echo "Successfully installed kubectl to ${INSTALL_DIR}"
    echo "Please add ${INSTALL_DIR} to your PATH"
fi