#!/usr/bin/env -S nix shell nixpkgs#bash nixpkgs#git nixpkgs#python3 nixpkgs#coreutils --command bash

# The pinned revision is cloned because the fetched tarball lacks the history and tags needed for version discovery.
# Print unifiCoreVersion and unifiMcpSharedVersion for the two workspace libraries.

set -euo pipefail

WORKDIR=$(mktemp -d)
trap 'rm -rf "${WORKDIR}"' EXIT

git clone --quiet "https://github.com/${GH_OWNER}/${GH_REPO}.git" "${WORKDIR}/upstream"
git -C "${WORKDIR}/upstream" checkout --quiet --detach "${NEW_REV}"

VERSIONS=$(python3 "${WORKDIR}/upstream/scripts/package_versions.py")

CORE=$(sed -n 's/^core=//p' <<<"${VERSIONS}")
SHARED=$(sed -n 's/^shared=//p' <<<"${VERSIONS}")

if [[ -z "${CORE}" || -z "${SHARED}" ]]; then
  echo "error: ${GH_OWNER}/${GH_REPO} scripts/package_versions.py printed no version at ${NEW_REV}" >&2
  exit 1
fi

echo "unifiCoreVersion=${CORE}"
echo "unifiMcpSharedVersion=${SHARED}"
