# Sourced by SSH login (/etc/profile.d) and interactive shells (/etc/bash.bashrc).
# Platform values are baked into the image at build time. A non-empty value
# already in the environment wins, same rule as DockerSpaces init_env.sh.
if [ -n "${ROBODOJO_ENV_READY:-}" ]; then
    return 0 2>/dev/null || exit 0
fi

export PLATFORM="${PLATFORM:-datacanvas}"
export STORAGE_MOUNT_ROOT="${STORAGE_MOUNT_ROOT:-/root/nas/external}"
export PROJECT_NAME="${PROJECT_NAME:-robodojo}"
export PROJECT_STORAGE_ROOT="${PROJECT_STORAGE_ROOT:-${STORAGE_ROOT:-${STORAGE_MOUNT_ROOT}/${PROJECT_NAME}}}"
export STORAGE_ROOT="$PROJECT_STORAGE_ROOT"
export DATA_DIR="${DATA_DIR:-${PROJECT_STORAGE_ROOT}/datasets}"
export OUTPUT_DIR="${OUTPUT_DIR:-${PROJECT_STORAGE_ROOT}/outputs}"
export MODEL_CACHE_DIR="${MODEL_CACHE_DIR:-${STORAGE_MOUNT_ROOT}/cache}"
export CONDA_ROOT="${CONDA_ROOT:-/root/miniconda3}"
export ASSETS_LINK_TARGET="${ASSETS_LINK_TARGET:-${MODEL_CACHE_DIR}/robodojo_assets_repo/Assets}"
export TMPDIR="${TMPDIR:-/tmp}"
export RUNTIME_CACHE_DIR="${RUNTIME_CACHE_DIR:-${TMPDIR}/robodojo-${UID:-0}/${PROJECT_NAME}}"
export TRITON_CACHE_DIR="${TRITON_CACHE_DIR:-${RUNTIME_CACHE_DIR}/triton}"
export TORCH_EXTENSIONS_DIR="${TORCH_EXTENSIONS_DIR:-${RUNTIME_CACHE_DIR}/torch_extensions}"
export HF_HOME="${HF_HOME:-${MODEL_CACHE_DIR}/huggingface}"
export HF_HUB_CACHE="${HF_HUB_CACHE:-${HF_HOME}/hub}"
export HF_DATASETS_CACHE="${HF_DATASETS_CACHE:-${HF_HOME}/datasets}"
export HF_ENDPOINT="${HF_ENDPOINT:-https://hf-mirror.com}"
export HF_LEROBOT_HOME="${HF_LEROBOT_HOME:-${DATA_DIR}/lerobot}"
export TRANSFORMERS_CACHE="${TRANSFORMERS_CACHE:-${HF_HUB_CACHE}}"
export TORCH_HOME="${TORCH_HOME:-${MODEL_CACHE_DIR}/torch}"
export WANDB_DIR="${WANDB_DIR:-${OUTPUT_DIR}/wandb}"

if [ -d /workspace/RoboDojo ]; then
    ln -sfn "${ASSETS_LINK_TARGET}" /workspace/RoboDojo/Assets
fi

# Isaac Sim writes the Omniverse texture cache to /root/.cache/ov. On the
# cloud overlay that directory fills the 49G system disk. The NAS is mounted
# only at runtime, so do this before Isaac starts and do not bake the cache
# into the image. Skip when the mount is absent so a local run does not
# create /root/nas/external on the writable layer.
if [ -d "${STORAGE_MOUNT_ROOT}" ]; then
    mkdir -p "${STORAGE_MOUNT_ROOT}/cache/ov" /root/.cache
    if [ ! -L /root/.cache/ov ]; then
        rm -rf /root/.cache/ov
        ln -sfn "${STORAGE_MOUNT_ROOT}/cache/ov" /root/.cache/ov
    fi
fi

if [ -n "${BASH_VERSION:-}" ] && [ -f /root/miniconda3/etc/profile.d/conda.sh ]; then
    . /root/miniconda3/etc/profile.d/conda.sh
fi

export ROBODOJO_ENV_READY=1
