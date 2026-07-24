#!/usr/bin/env bash

set -euo pipefail

# Determine Version
if [ "${VERSION:-latest}" == "latest" ]; then
    VERSION=$(curl --silent --fail --retry 3 https://dl.k8s.io/release/stable.txt)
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

DOWNLOAD_URL="https://dl.k8s.io/release/${VERSION}/bin/${OS}/${ARCH}/${BINARY}"

# Create a tool directory
INSTALL_DIR="${HOME}/.kubectl-action"
mkdir -p "${INSTALL_DIR}"

curl --retry 3 --fail --location "${DOWNLOAD_URL}" --output "${INSTALL_DIR}/${BINARY}"
curl --retry 3 --fail --location --silent "${DOWNLOAD_URL}.sha256" --output "${INSTALL_DIR}/${BINARY}.sha256"

# Verify checksum — a truncated/corrupted download would otherwise segfault at first use
EXPECTED_SHA=$(cat "${INSTALL_DIR}/${BINARY}.sha256")
if command -v sha256sum >/dev/null 2>&1; then
    ACTUAL_SHA=$(sha256sum "${INSTALL_DIR}/${BINARY}" | awk '{print $1}')
else
    ACTUAL_SHA=$(shasum -a 256 "${INSTALL_DIR}/${BINARY}" | awk '{print $1}')
fi

if [ "${EXPECTED_SHA}" != "${ACTUAL_SHA}" ]; then
    echo "Checksum verification failed for kubectl ${VERSION}"
    echo "Expected: ${EXPECTED_SHA}"
    echo "Actual:   ${ACTUAL_SHA}"
    rm -f "${INSTALL_DIR}/${BINARY}" "${INSTALL_DIR}/${BINARY}.sha256"
    exit 1
fi
echo "Checksum verified: ${ACTUAL_SHA}"
rm -f "${INSTALL_DIR}/${BINARY}.sha256"

chmod +x "${INSTALL_DIR}/${BINARY}"

# Smoke test — fail the install step if the binary doesn't run
"${INSTALL_DIR}/${BINARY}" version --client

# Add to GITHUB_PATH if running in GitHub Actions
if [ -n "${GITHUB_PATH:-}" ]; then
    echo "${INSTALL_DIR}" >> "${GITHUB_PATH}"
    echo "Successfully installed kubectl to ${INSTALL_DIR} and added to PATH"
else
    echo "Successfully installed kubectl to ${INSTALL_DIR}"
    echo "Please add ${INSTALL_DIR} to your PATH"
fi
