#!/usr/bin/env bash
set -euo pipefail

[[ $# -ge 1 ]] || {
	echo "Usage: $0 ARMBIAN_DIR [KEY=VALUE ...]" >&2
	exit 1
}
bundle=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
bash "$bundle/install.sh" "$1"
cd -- "$1"
shift
# The image version comes from the VERSION file of the Armbian tree unless REVISION is set.
# Extra KEY=VALUE arguments override the profile, e.g. RELEASE=trixie BOARD=napi-c-sdnand.
args=("$@")
[[ -z ${REVISION:-} ]] || args=("REVISION=${REVISION}" "${args[@]}")
exec ./compile.sh build napi-compact "${args[@]}"
