# LLVM BOLT 跨基本块常量传播与立即数乘法折叠

[代码补丁](bolt-opt.patch) · [Docker 镜像](bolt-opt.tar.gz) · [设计与实验报告](设计与实验报告.md) · [实验汇总](results-v2/summary.csv) · [原始数据](results-v2/raw.csv)

项目基于 [LLVM main 1a35b54ddfe7](https://github.com/llvm/llvm-project/tree/1a35b54ddfe7df5995d96b4de0e1c29aba173fad)，面向 Linux x86-64。补丁包含两项默认关闭的优化及对应的 LLVM 回归测试。

## 使用 Docker 一键复现

在支持 Linux amd64 容器的 Docker 环境中，从仓库根目录执行以下命令。镜像已包含 `llvm-bolt`、20 个测试内核和一键测试脚本，无需在主机上编译 LLVM。测量性能时请使用原生 x86-64 主机。

```sh
docker load -i bolt-opt.tar.gz
mkdir -p rerun
docker run --rm --platform linux/amd64 -v "$PWD/rerun:/app/results" bolt-opt:2.0
```

容器自动执行 [scripts/run.py](scripts/run.py)。每个内核先校验 100,011 组输入，再进行 16 对正式计时，每次 3000 万轮。校验失败时脚本会停止并返回非零退出码。

**验收结果**应包含 20 个内核的 `PASS` 记录、20 行汇总数据和 320 对计时样本。9 个内核发生改写，其余 11 个的开关前后 ELF 文件应逐字节一致。不同主机的计时结果会有波动。

若只需快速检查，在导入镜像后执行以下命令。该命令保留正确性校验，缩短计时且不挂载结果目录，不会覆盖正式结果。

```sh
docker run --rm --platform linux/amd64 bolt-opt:2.0 --rounds 2 --iterations 10000
```

## 仓库结构

| 路径 | 内容与用途 |
|---|---|
| [设计与实验报告.md](设计与实验报告.md) | 优化动机、算法与实现、实验分析和局限性 |
| [bolt-opt.patch](bolt-opt.patch) | 基于上述 LLVM 提交的完整补丁，含两项回归测试 |
| [bolt-opt.tar.gz](bolt-opt.tar.gz) | 可直接导入的 Linux amd64 镜像，入口为 `/app/scripts/run.py` |
| [bench/](bench/) | [分支内核](bench/guards.S)、[乘法内核](bench/kernel.S)、[哈希负载](bench/hash.c)、参考计算和计时逻辑 |
| [scripts/](scripts/) | 构建 BOLT 和负载、运行实验、比较二进制、打包及校验镜像 |
| [results-v2/](results-v2/) | 正式实验数据、反汇编、回归记录和独立保存的预实验数据 |
| [Dockerfile](Dockerfile) | 使用本地构建产物生成镜像 |
| [requirements-build.txt](requirements-build.txt) | 固定构建工具 CMake 3.31.6 和 Ninja 1.13.2 的版本 |

镜像中的可执行文件为 `/app/bin/llvm-bolt`，负载位于 `/app/workloads/`。可单独查看工具版本和补丁基线。

```sh
docker run --rm --platform linux/amd64 --entrypoint /app/bin/llvm-bolt bolt-opt:2.0 --version
```

## 如何核对结果

复现时，容器将正式结果写入挂载的 `rerun/`。下表链接指向提交时的对应数据。

| 输出 | 核对内容 |
|---|---|
| [summary.csv](results-v2/summary.csv) | 每个内核一行。`removed` 是删除的条件跳转或乘法数，`speedup` 是配对 CPU 时间比值的中位数 |
| [raw.csv](results-v2/raw.csv) | 默认共 320 对样本，包含执行顺序、CPU 时间、墙钟时间和结果摘要 |
| [checks.csv](results-v2/checks.csv) | 20 个内核的校验结果、指令数及 ELF 哈希。11 个未改写内核的 `off_sha` 和 `on_sha` 应相同 |
| [details/](results-v2/details/) | 各内核的 BOLT 日志、反汇编和只分析模式的记录。例如对照 guards 的[关闭版本](results-v2/details/guards.off.asm)与[开启版本](results-v2/details/guards.on.asm) |
| [environment.txt](results-v2/environment.txt) | CPU、运行参数、BOLT 版本和可执行文件哈希 |

[pilot/](results-v2/pilot/) 单独保存初版策略的预实验，用于分析 `live_flags` 的性能变化。默认复现执行最终策略，不会重新生成预实验数据。

## 优化选项

| 命令行选项 | 行为 |
|---|---|
| `--inter-bb-const-prop` | 传播寄存器常量，并删除满足条件的比较和分支 |
| `--inter-bb-const-prop --redundant-branch-elimination=0` | 只输出可证明的分支计数，保留 CFG |
| `--x86-fold-imul` | 独立启用乘法折叠，可以与前者组合 |

[测试脚本](scripts/run.py) 对两组使用相同的基础参数 `--lite=0 --no-threads --bolt-info=0 --peepholes=none`。实验组额外启用 `--x86-fold-imul --inter-bb-const-prop`。默认固定到允许使用的最小编号 CPU。原实验使用逻辑 CPU 26，若本机允许使用该核，可在镜像名后附加 `--cpu 26`。

## 可选的本地构建

只运行上面的 Docker 测试可以跳过本节。源码重建需要 Linux x86-64、GCC/G++、GNU gold、Git、curl、binutils、uv，以及 Python 3.10 或更新版本。以下命令在仓库内创建虚拟环境，已有环境可跳过创建步骤。

```sh
mkdir -p .migration/tmp
export TMPDIR="$PWD/.migration/tmp" UV_CACHE_DIR="$PWD/.migration/cache"
export UV_PYTHON_DOWNLOADS=never PYTHONNOUSERSITE=1
uv venv --python /usr/bin/python3 .venv
uv pip install --python "$PWD/.venv/bin/python" -r requirements-build.txt
uv pip check --python "$PWD/.venv/bin/python"
```

### 构建并运行

[构建脚本](scripts/build.sh) 按 SHA-256 校验 LLVM 源码包，在 `.migration/tmp/` 下检查并应用补丁，生成 `bin/llvm-bolt` 和从 LLVM 源码提取的 `bin/LLVM-LICENSE.txt`。[负载脚本](scripts/workloads.sh) 将测试程序生成到 `workloads/`。这些本地构建产物已由 Git 忽略。

工具只构建 X86 目标，不包含插桩运行库。C++ 编译参数为 `-O0 -DNDEBUG`，因此工具版本信息显示 DEBUG。测试负载由 GCC 以 `-O2` 编译。

```sh
JOBS=8 scripts/build.sh
scripts/workloads.sh
.venv/bin/python scripts/run.py --out rerun
```

### 检查补丁和回归测试

补丁修改了 5 个 LLVM 源文件，并增加 2 个测试。通用分析和分支改写位于 `BinaryPasses.h/.cpp`，`BinaryPassManager.cpp` 注册优化阶段，`MCPlusBuilder.h` 和 `X86MCPlusBuilder.cpp` 分别定义目标接口和 x86 指令语义。[补丁核对记录](results-v2/patch-check.log) 列出了全部路径。

如果已有对应提交的干净 llvm-project 源码树，可单独检查补丁。将第一行替换为实际源码目录。

```sh
LLVM_SRC=/path/to/llvm-project
GIT_CEILING_DIRECTORIES="$(dirname "$LLVM_SRC")" git -C "$LLVM_SRC" apply --check --verbose "$PWD/bolt-opt.patch"
```

完成本地构建后，执行 `scripts/compare.sh` 可独立核对 11 个未改写内核，示例见 [cmp.log](results-v2/cmp.log)。若 PATH 中还有 llvm-mc、llvm-objdump、FileCheck 和 ld.lld，可执行 `scripts/test-lit.sh`。提交时使用同一 LLVM 快照构建前三个工具，链接器为 ld.lld 14，见 [lit.log](results-v2/lit.log)。

### 重新打包与验证

完成工具和负载的本地构建后，运行 `docker build -t bolt-opt:local .` 可使用 Dockerfile 构建本地镜像。在 Ubuntu 22.04 上，也可以使用以下命令生成并校验单层归档。第一条命令会覆盖当前目录的 `bolt-opt.tar.gz`，请仅对可信归档执行验证脚本。

```sh
.venv/bin/python scripts/package.py
.venv/bin/python scripts/verify-image.py
```

本次验证环境没有 Docker 守护进程，未直接执行 `docker load` 或 `docker run`。已检查归档清单、OCI 摘要和动态依赖，并从解包目录运行短测，见 [image-smoke.log](results-v2/image-smoke.log)。短测使用宿主机内核，计时结果不纳入正式统计。
