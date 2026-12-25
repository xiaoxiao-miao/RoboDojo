# RoboDojo 评测指令

命令都在仓库根目录执行。策略服务在宿主机 STRIPE pixi 环境里，仿真在 Docker 镜像 `robodojo:cuda12.8` 里。两者用 WebSocket 通信。

权重只认 `XPolicyLab/policy/LeRobotBridge/configs/local_paths.env` 里的 `CKPT_PATH`。已经导出的同名环境变量不会被这个文件覆盖。`--ckpt` 只是结果目录里的标签，应写成 checkpoint `config.json` 的 `type`（这份末端 Pi0.5 是 `pi05`）。`ACTION_TYPE=ee`。

不要用 `docker/run_client.sh` 或 `docker/run_client_xpl.sh` 跑这条路径。

## 单任务

先起策略服务，再起仿真。服务留在前台。

终端 A：

```bash
env -u all_proxy -u ALL_PROXY \
  bash XPolicyLab/policy/LeRobotBridge/scripts/start_policy_server.sh
```

终端出现 `Policy server is listening on ws://0.0.0.0:19000` 之后，模型才加载完。这台机器默认 `HF_HUB_OFFLINE=1`，使用本地 Hugging Face 缓存。要重新下载时先 `export HF_HUB_OFFLINE=0`。

终端 B，默认 `stack_bowls`、`seed=0`、1 集：

```bash
bash XPolicyLab/policy/LeRobotBridge/scripts/eval_robodojo_docker.sh
```

指定集数：

```bash
bash XPolicyLab/policy/LeRobotBridge/scripts/eval_robodojo_docker.sh 10
```

换任务。`TASK_NAME` 必须在命令前导出，否则会被 `local_paths.env` 里的默认值盖住：

```bash
TASK_NAME=push_T bash XPolicyLab/policy/LeRobotBridge/scripts/eval_robodojo_docker.sh 25
```

换权重时在同一条命令前导出，不必改文件：

```bash
CKPT_PATH=/path/to/pretrained_model ACTION_TYPE=ee \
  env -u all_proxy -u ALL_PROXY \
  bash XPolicyLab/policy/LeRobotBridge/scripts/start_policy_server.sh
```

改了 `CKPT_PATH`、`ACTION_TYPE` 或适配器代码后，先在终端 A 按 Ctrl+C，再重新启动服务。正在跑的进程不会重读配置。

## 官方 benchmark

54 个可跑配置：42 个计分任务加 12 个 `*_random`。`--eval-num native` 使用 `task/RoboDojo/config/_task.yml`：多数任务 50 集，12 个泛化任务及其 `*_random` 各 25 集。榜上的种子 0、1、2 分开跑三遍。

先停掉终端 A 里的服务，避免两份模型抢同一张 GPU。每个任务会自己拉起并关掉策略服务。

先看将要执行的命令：

```bash
bash scripts/robodojo.sh benchmark \
  --policy-dir XPolicyLab/policy/LeRobotBridge \
  --ckpt pi05 \
  --policy-env pixi \
  --action-type ee \
  --env-cfg arx_x5 \
  --seed 0 \
  --eval-num native \
  --dry-run
```

去掉 `--dry-run` 后正式跑。种子 1、2 只改 `--seed`：

```bash
bash scripts/robodojo.sh benchmark \
  --policy-dir XPolicyLab/policy/LeRobotBridge \
  --ckpt pi05 \
  --policy-env pixi \
  --action-type ee \
  --env-cfg arx_x5 \
  --seed 0 \
  --eval-num native
```

只跑其中几个任务时加上 `--only`：

```bash
bash scripts/robodojo.sh benchmark \
  --policy-dir XPolicyLab/policy/LeRobotBridge \
  --ckpt pi05 \
  --policy-env pixi \
  --action-type ee \
  --env-cfg arx_x5 \
  --seed 0 \
  --eval-num native \
  --only stack_bowls,push_T
```

`benchmark` 不执行 `eval.sh`。它按任务调用 `setup_eval_policy_server.sh` 和 `setup_eval_env_client.sh`。`local_paths.env` 里的 `EVAL_NUM=1` 不会改掉 `--eval-num native`。

终端里一行 `RUN` 要等整个任务结束才打印下一条。单步进度在 `smoke_results/<run_id>/logs/<task>.log`。

## 汇总

```bash
bash scripts/robodojo.sh summarize
```

写出 `eval_result/RoboDojo/_summary.md`。同一策略、机体、种子只保留时间戳最新的一次。有记录的任务都会给出成功率和得分，集数写在括号里，上限是独立任务 50 集、泛化任务每一侧 25 集。泛化任务把标准侧和 `*_random` 合到同一行。表最后一行是这些任务的等权平均。没有 `_result.json` 的任务留空，不进平均。

## 结果位置

```text
eval_result/RoboDojo/<task>/LeRobotBridge/arx_x5/<seed>_ckpt_name=<type>,action_type=ee/<run_id>/
```

一集结束后目录里有 `_result.json` 和 `episode_*.mp4`。中途异常退出时可能只有空的 `_stream/`。
