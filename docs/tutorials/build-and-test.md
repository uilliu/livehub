# 首次构建与测试

本教学带你在仓库根跑通 `livehub-core` 的环境检查、Debug 构建与单元测试，最后用统一门禁验证一次完整流程。所有命令都不依赖机器特定路径；按系统选 `.sh`（类 Unix / Git Bash）或 `.ps1`（Windows PowerShell）。

> 只做一次构建实验可以在当前分支直接执行；真正改代码时请按 [CONTRIBUTING.md](../../CONTRIBUTING.md) 从 `develop` 建 worktree。脚本契约见 [scripts.md](../reference/scripts.md)。

## 前置条件

- Git、CMake ≥ 3.10、C++17 编译器（Gate 的 env-check 会逐项核对）。
- 单元测试使用 GoogleTest，由 CMake `FetchContent` 在配置阶段从 GitHub 拉取 `v1.14.0`，因此首次配置需要网络。

## 步骤 1：检查环境

```bash
bash scripts/env-check.sh
```

```powershell
powershell -File scripts/env-check.ps1
```

缺依赖时运行 `bash scripts/install-deps.sh`（或 `powershell -File scripts/install-deps.ps1`）获取安装指引。

## 步骤 2：构建 `livehub-core` 并运行测试

```bash
bash scripts/build-core.sh
```

```powershell
powershell -File scripts/build-core.ps1
```

脚本依次完成：

1. `cmake -S livehub-core -B livehub-core/build -DCMAKE_BUILD_TYPE=Debug -DLIVEHUB_ENABLE_TESTS=ON`
2. `cmake --build livehub-core/build --parallel`
3. `ctest --output-on-failure`（在 `livehub-core/build` 下执行）

在 `livehub-core/tests/` 可以看到当前测试用例，例如 `test_detector.cpp`、`test_huawei_dual_parser.cpp`、`test_converter.cpp`、`test_xmp_writer.cpp`、`test_error_codes.cpp`。想单独跑一个测试时，可在 `livehub-core/build` 下用 `ctest -R <测试名> --output-on-failure`。

## 步骤 3：跑统一门禁

```bash
bash scripts/gate.sh
```

```powershell
powershell -File scripts/gate.ps1
```

`scripts/gate.*` 是 PR 与发版前的**统一门禁**，顺序为 env-check → deps-audit → check-doc-sync → configure + build core → ctest，失败即指出失败步骤。不要用单独跑 `build-core` 或 `preflight` 代替门禁；发版预检还要加 `--release`，细节见 [执行一次版本发布](../how-to/cut-a-release.md) 与 [scripts.md](../reference/scripts.md)。

## 步骤 4：确认验证证据

按 [AGENTS.md](../../AGENTS.md) 的「验证证据」要求，任何「已修复 / 已验证」声明都要附可复现输出（测试名 + 输出、命令输出或截图路径）。门禁绿只是最小门槛；改动格式或元数据时，还须提供转换前后断言（格式识别、关键元数据、视频流完整性）与对应测试输出。

## 下一步

- 要新增转换路径：读 [新增厂商转换路径](../how-to/add-format-converter.md)。
- 要理解代码为何这样分层：读 [工程架构](../explanation/architecture.md) 与 [MVP 架构设计](../explanation/mvp-architecture-design.md)。
- 要写合规提交与 PR：回到 [CONTRIBUTING.md](../../CONTRIBUTING.md)，再按需读 `docs/reference/` 中的 SSOT。
