#!/usr/bin/env -S nix shell nixpkgs#bash nixpkgs#git nixpkgs#python3 nixpkgs#coreutils --command bash

# flake-lib artifactHook. flake-lib invokes it with NEW_REV / FLAKE_ROOT / GH_OWNER / GH_REPO.
# It prints unifiCoreVersion and unifiMcpSharedVersion, the versions hatch-vcs would give the two
# workspace libraries this recipe builds out of the pinned tree. Needs full history and tags, which
# the fetched tarball does not carry, so it works in a clone of the pinned revision.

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
