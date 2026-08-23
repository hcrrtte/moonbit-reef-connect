# 八月官方 MoonBit Hackathon 本地验收自查

检查日期：2026-08-24
检查范围：本地工作区、MoonBit 构建/测试工具链、CI 配置和可复现基准

## 总体判断

项目是可构建的 MoonBit 模块，具备 README、Apache-2.0 许可证、模块化
源码、边界测试、跨目标测试、CI 配置和可运行 CLI。基准输出由程序运行时
计算，记录见 [docs/benchmark.md](benchmark.md)。

本文件只记录可由本地命令复核的证据，不把合成示例数据表述为现场观测，
也不把基准数字当成跨机器的性能承诺。夹具来源和适用边界见
[docs/data-sources.md](data-sources.md)。

## 自查矩阵

| 项目 | 本地证据 | 结果 |
| --- | --- | --- |
| MoonBit 工程结构 | moon.mod、根 src/moon.pkg、7 个功能子包和可执行入口 | 通过 |
| 生产源码规模 | 46 个生产 .mbt 文件；物理 7,678 行，有效 6,167 行 | 通过 |
| 测试规模 | 18 个测试 .mbt 文件；物理 1,494 行，有效 1,260 行；全目标测试通过 | 通过 |
| 工具链 | moon 0.1.20260819、MoonC 0.10.9；CI 使用官方稳定安装脚本 | 通过 |
| 严格检查 | moon fmt --check、moon check --target all --deny-warn | 通过 |
| 构建与接口 | moon build、moon info，生成接口无未提交差异 | 通过 |
| CLI 示例 | moon run src/main.mbt -- sim、JSON/GeoJSON/CSV 导出 | 通过 |
| 可复现基准 | 固定 12 节点、80 粒子/节点、3 个种子，benchmark 命令成功输出 | 通过 |
| CI | Ubuntu、macOS、Windows；格式、全目标检查/构建/测试、native coverage、CLI smoke test | 通过 |
| 许可证 | 根目录 LICENSE 为 Apache License 2.0，README 有入口 | 通过 |
| 版本历史 | 功能按类型、分析、网络、CLI 和文档阶段形成可追踪提交 | 通过 |

## 复核命令

在仓库根目录执行：

    moon version --all
    moon fmt --check
    moon check --deny-warn
    moon check --target all --deny-warn
    moon build
    moon test --target all --deny-warn
    moon test --target native --deny-warn --enable-coverage
    moon info
    moon run src/main.mbt -- sim
    moon run src/main.mbt -- benchmark

规模统计使用“非空且非 `//` 注释行”作为有效行定义。使用 PowerShell
逐个文件调用 `[System.IO.File]::ReadAllLines`，避免管道折叠行数；生产
文件以文件名不匹配 `_test.mbt` 定义，测试文件以该后缀定义。

## CI 审阅

.github/workflows/test.yml 使用官方 MoonBit 安装脚本，并在三个操作系统
上执行相同的质量门禁。`moon info` 后通过 `git diff --exit-code` 检查生成
接口；native coverage 作为可观察指标输出；`sim` 和 benchmark 作为 CLI
smoke test 验证计算链路可运行。

## 数据与解释边界

仓库内的 Paracel、Spratly 和 benchmark 节点是可重复的计算夹具，用来验证
算法、数据格式和回归行为。它们不代表经过现场校准的海洋观测数据。实际
研究使用时，应替换为经过质量控制的礁区、海流和生活史参数。
