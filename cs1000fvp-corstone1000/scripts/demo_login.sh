#!/bin/bash
set -e
set -u
set -o pipefail

echo "[INFO] Demo Mode"

PROJECT_ROOT="${HOME}/corstone1000"
RUNFVP="${PROJECT_ROOT}/meta-arm/scripts/runfvp"
CONF="${PROJECT_ROOT}/build/tmp/deploy/images/corstone1000-fvp/corstone1000-recovery-image-corstone1000-fvp.fvpconf"

cd "${PROJECT_ROOT}"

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
  echo "[INFO] Demo mode requires valid prebuilt artifacts."
  exit 1
fi

echo "[INFO] Launching FVP..."
"${RUNFVP}" --verbose "${CONF}"

echo "[INFO] Connect to login console:"
echo "telnet localhost 5000"
echo "[INFO] Expected: corstone1000-fvp login:"
