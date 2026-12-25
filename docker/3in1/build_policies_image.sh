#!/usr/bin/env bash
# Extend robodojo:cuda12.8 with conda envs starVLA, vpp2, and openwam.
#
#   PLATFORM=datacanvas bash docker/3in1/build_policies_image.sh
#   PLATFORM=local      bash docker/3in1/build_policies_image.sh
#
# PLATFORM selects docker/3in1/platforms/<PLATFORM>.env and bakes those values
# into the image, matching DockerSpaces/steps_to_go/1_build_image.sh.
#
# Environment:
#   BASE_IMAGE    default: v7 image if present, otherwise robodojo:cuda12.8
#   IMAGE_TAG     default robodojo:cuda12.8-policies-<PLATFORM>-v9
#   STARVLA_GIT   default https://github.com/starVLA/starVLA.git
#   VPP2_GIT      default https://github.com/roboterax/video-prediction-policy-2.git
#   OPENWAM_GIT   default https://github.com/xiaoxiao-miao/OpenWAM.git
#   OPENWAM_REV   default bc1de51ddb677bb68c44a704f7963519a85eaeab
#   LIBERO_GIT    default https://github.com/Lifelong-Robot-Learning/LIBERO.git
#   PIP_INDEX_URL, TORCH_CU124_INDEX, TORCH_CU130_INDEX
set -euo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../.." && pwd)"
PLATFORM="${PLATFORM:-datacanvas}"
case "${PLATFORM}" in
  local|datacanvas) ;;
  *) echo "[build] unknown PLATFORM=${PLATFORM} (expected datacanvas or local)" >&2; exit 2 ;;
esac
platform_file="${ROOT}/docker/3in1/platforms/${PLATFORM}.env"
set -a
# shellcheck disable=SC1090
source "${platform_file}"
set +a

IMAGE_TAG="${IMAGE_TAG:-robodojo:cuda12.8-policies-${PLATFORM}-v9}"
V7_IMAGE="robodojo:cuda12.8-policies-${PLATFORM}-v7"
STARVLA_GIT="${STARVLA_GIT:-https://github.com/starVLA/starVLA.git}"
VPP2_GIT="${VPP2_GIT:-https://github.com/roboterax/video-prediction-policy-2.git}"
OPENWAM_GIT="${OPENWAM_GIT:-https://github.com/xiaoxiao-miao/OpenWAM.git}"
OPENWAM_REV="${OPENWAM_REV:-bc1de51ddb677bb68c44a704f7963519a85eaeab}"
LIBERO_GIT="${LIBERO_GIT:-https://github.com/Lifelong-Robot-Learning/LIBERO.git}"

if [[ -z "${BASE_IMAGE:-}" ]]; then
  if docker image inspect "${V7_IMAGE}" >/dev/null 2>&1; then
    BASE_IMAGE="${V7_IMAGE}"
  else
    BASE_IMAGE="robodojo:cuda12.8"
  fi
fi
if [[ "${BASE_IMAGE}" == "${V7_IMAGE}" ]]; then
  DOCKERFILE="${ROOT}/docker/3in1/Dockerfile.openwam"
else
  DOCKERFILE="${ROOT}/docker/3in1/Dockerfile.policies"
fi

if ! docker image inspect "${BASE_IMAGE}" >/dev/null 2>&1; then
  echo "[build] base image ${BASE_IMAGE} not found" >&2
  exit 1
fi

echo "[build] platform=${PLATFORM} storage=${STORAGE_MOUNT_ROOT} conda=${CONDA_ROOT}"
echo "[build] base=${BASE_IMAGE} dockerfile=$(basename "${DOCKERFILE}")"
echo "[build] starVLA=${STARVLA_GIT}"
echo "[build] vpp2=${VPP2_GIT}"
echo "[build] openwam=${OPENWAM_GIT} rev=${OPENWAM_REV}"
echo "[build] libero=${LIBERO_GIT}"
docker build --network host \
  --build-arg BASE_IMAGE="${BASE_IMAGE}" \
  --build-arg PLATFORM="${PLATFORM}" \
  --build-arg PROJECT_NAME="${PROJECT_NAME:-robodojo}" \
  --build-arg STORAGE_MOUNT_ROOT="${STORAGE_MOUNT_ROOT}" \
  --build-arg CONDA_ROOT="${CONDA_ROOT}" \
  --build-arg ASSETS_LINK_TARGET="${ASSETS_LINK_TARGET}" \
  --build-arg HF_HUB_OFFLINE="${HF_HUB_OFFLINE}" \
  --build-arg TRANSFORMERS_OFFLINE="${TRANSFORMERS_OFFLINE}" \
  --build-arg HF_DATASETS_OFFLINE="${HF_DATASETS_OFFLINE}" \
  --build-arg PIP_INDEX_URL="${PIP_INDEX_URL:-https://pypi.org/simple}" \
  --build-arg TORCH_CU124_INDEX="${TORCH_CU124_INDEX:-https://download.pytorch.org/whl/cu124}" \
  --build-arg TORCH_CU130_INDEX="${TORCH_CU130_INDEX:-https://download.pytorch.org/whl/cu130}" \
  --build-arg STARVLA_GIT="${STARVLA_GIT}" \
  --build-arg VPP2_GIT="${VPP2_GIT}" \
  --build-arg OPENWAM_GIT="${OPENWAM_GIT}" \
  --build-arg OPENWAM_REV="${OPENWAM_REV}" \
  --build-arg LIBERO_GIT="${LIBERO_GIT}" \
  --build-context "xpolicylab=${ROOT}/XPolicyLab" \
  --build-context "platforms=${ROOT}/docker/3in1/platforms" \
  --build-context "scripts=${ROOT}/docker/3in1" \
  -f "${DOCKERFILE}" \
  -t "${IMAGE_TAG}" \
  "${ROOT}/docker/3in1/policy_envs"

echo "[build] ${IMAGE_TAG} ready"
echo "[build] PLATFORM=${PLATFORM} STORAGE_MOUNT_ROOT=${STORAGE_MOUNT_ROOT}"
echo "[build] CONDA_ROOT=${CONDA_ROOT}"
echo "[build] ASSETS_LINK_TARGET=${ASSETS_LINK_TARGET}"
echo "[build] starVLA=${STARVLA_GIT}"
echo "[build] vpp2=${VPP2_GIT}"
echo "[build] openwam=${OPENWAM_GIT} rev=${OPENWAM_REV}"
echo "[build] libero=${LIBERO_GIT}"
