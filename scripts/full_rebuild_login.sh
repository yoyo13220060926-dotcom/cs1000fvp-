#!/bin/bash
set -e
set -u
set -o pipefail

echo "[INFO] Full rebuild mode"

export ARM_FVP_EULA_ACCEPT=1
export LICENSE_FLAGS_ACCEPTED="Arm-FVP-EULA"

PROJECT_ROOT="${HOME}/corstone1000"
RUNFVP="${PROJECT_ROOT}/meta-arm/scripts/runfvp"
CONF="${PROJECT_ROOT}/build/tmp/deploy/images/corstone1000-fvp/corstone1000-recovery-image-corstone1000-fvp.fvpconf"

cd "${PROJECT_ROOT}"

echo "[INFO] Cleaning build..."
rm -rf build

echo "[INFO] Building..."
# NOTE: currently fails at python3-maturin-native — see docs/KNOWN_ISSUES.md
kas build meta-arm/kas/corstone1000-fvp.yml:meta-arm/ci/debug.yml

echo "[INFO] Detecting Yocto environment script..."
OE_INIT=""
if [ -f "${PROJECT_ROOT}/oe-init-build-env" ]; then
  OE_INIT="${PROJECT_ROOT}/oe-init-build-env"
elif [ -f "${PROJECT_ROOT}/poky/oe-init-build-env" ]; then
  OE_INIT="${PROJECT_ROOT}/poky/oe-init-build-env"
elif [ -f "${PROJECT_ROOT}/core/oe-init-build-env" ]; then
  OE_INIT="${PROJECT_ROOT}/core/oe-init-build-env"
fi

if [ -z "${OE_INIT}" ]; then
  echo "[ERROR] Could not find oe-init-build-env"
  exit 1
fi

echo "[INFO] Loading Yocto environment from: ${OE_INIT}"
set +u
# shellcheck disable=SC1090
source "${OE_INIT}" build > /dev/null
set -u

cd "${PROJECT_ROOT}"

if [ ! -f "${CONF}" ]; then
  echo "[ERROR] Missing FVP config: ${CONF}"
  exit 1
fi

echo "[INFO] Launching FVP..."
"${RUNFVP}" --verbose "${CONF}"

echo "[INFO] Connect to login console:"
echo "telnet localhost 5000"
