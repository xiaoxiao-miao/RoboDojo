#!/usr/bin/env bash
# docker run entrypoint. SSH logins do not execute this file; they source
# /opt/robodojo/init_env.sh from /etc/profile.d and /etc/bash.bashrc.
set -euo pipefail

# shellcheck disable=SC1091
. /opt/robodojo/init_env.sh

set +u
conda activate RoboDojo
cd /workspace/RoboDojo
exec "$@"
