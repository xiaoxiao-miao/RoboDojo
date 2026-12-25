#!/usr/bin/env bash
# Run the RoboDojo sim client in Docker against a policy server already running on the host.
#
#   bash docker/run_client_xpl.sh --task stack_bowls --policy ACT --ckpt act-stack_bowls-seed0 \
#     [--port 9999] [--action-type joint] [--eval-num 1] [--seed 0] [--env-gpu 0] [-- extra client args]
#
# Env: CLIENT_IMAGE (default: robodojo-roboprobe:cuda12.8)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLIENT_IMAGE="${CLIENT_IMAGE:-robodojo-roboprobe:cuda12.8}"
CONTAINER_ROOT="/workspace/RoboDojo"

task=""
policy="ACT"
ckpt=""
port="9999"
action_type="joint"
eval_num="1"
seed="0"
env_gpu="0"
extra=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --task) task="$2"; shift 2 ;;
    --policy) policy="$2"; shift 2 ;;
    --ckpt) ckpt="$2"; shift 2 ;;
    --port) port="$2"; shift 2 ;;
    --action-type) action_type="$2"; shift 2 ;;
    --eval-num) eval_num="$2"; shift 2 ;;
    --seed) seed="$2"; shift 2 ;;
    --env-gpu) env_gpu="$2"; shift 2 ;;
    --) shift; extra=("$@"); break ;;
    -h|--help) sed -n '2,7p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "[client] unknown argument: $1" >&2; exit 2 ;;
  esac
done

[[ -n "${task}" && -n "${ckpt}" ]] || { echo "[client] --task and --ckpt are required" >&2; exit 2; }
[[ -d "${ROOT}/XPolicyLab/policy/${policy}" ]] || { echo "[client] no such policy: XPolicyLab/policy/${policy}" >&2; exit 2; }

mkdir -p "${ROOT}/eval_result" "${HOME}/.cache/warp" "${HOME}/.local/share/ov" "${HOME}/.cache/ov"

tty_args=()
[[ -t 0 && -t 1 ]] && tty_args=(-it)

exec docker run --rm "${tty_args[@]}" --gpus all --network host --ipc host \
  -v "${ROOT}/Assets:${CONTAINER_ROOT}/Assets:ro" \
  -v "${ROOT}/Assets:${ROOT}/Assets:ro" \
  -v "${ROOT}/eval_result:${CONTAINER_ROOT}/eval_result" \
  -v "${ROOT}/XPolicyLab/policy/${policy}:${CONTAINER_ROOT}/XPolicyLab/policy/${policy}:ro" \
  -v "${HOME}/.cache/warp:/root/.cache/warp" \
  -v "${HOME}/.local/share/ov:/root/.local/share/ov" \
  -v "${HOME}/.cache/ov:/root/.cache/ov" \
  "${CLIENT_IMAGE}" \
  bash scripts/robodojo.sh client \
    --task "${task}" --policy-name "${policy}" \
    --policy-host 127.0.0.1 --policy-port "${port}" \
    --ckpt "${ckpt}" --action-type "${action_type}" \
    --eval-num "${eval_num}" --seed "${seed}" --env-gpu "${env_gpu}" \
    "${extra[@]}"
