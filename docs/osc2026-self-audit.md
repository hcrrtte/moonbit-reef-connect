# 八月官方 MoonBit Hackathon 本地验收自查

检查日期：2026-08-24
检查范围：本地工作区、MoonBit 构建/测试工具链、CI 配置和可复现基准

## 总体判断

本地验收条件已具备：项目是可构建的 MoonBit 模块，README、Apache-2.0
许可证、模块化源码、边界测试、跨目标测试、CI 配置和可运行 CLI 均已
就绪。基准输出由程序运行时计算，记录见
[docs/benchmark.md](benchmark.md)。

本文件只记录可由本地命令复核的证据，不把合成示例数据表述为现场观测，
也不把基准数字当成跨机器的性能承诺。

## 自查矩阵

| 项目 | 本地证据 | 结果 |
| --- | --- | --- |
| MoonBit 工程结构 | moon.mod、根 src/moon.pkg、7 个功能子包和可执行入口 | 通过 |
| 生产源码规模 | 60 个 .mbt 文件共 7,132 行；排除 _test.mbt 后生产实现 6,016 行 | 通过 |
| 测试规模 | 1,116 行测试代码，55 个测试在 wasm、wasm-gc、js、native 均通过 | 通过 |
| 工具链 | moon 0.1.20260819、MoonC 0.10.9；检查使用官方稳定安装脚本 | 通过 |
| 严格检查 | moon fmt --check、moon check --target all --deny-warn | 通过 |
| 构建与接口 | moon build、moon info，生成接口无未提交差异 | 通过 |
| CLI 示例 | moon run src/main.mbt -- sim、JSON/GeoJSON/CSV 导出 | 通过 |
| 可复现基准 | 固定 12 节点、80 粒子/节点、3 个种子，benchmark 命令成功输出 | 通过 |
| CI | Ubuntu、macOS、Windows；格式、全目标检查/测试、native coverage、CLI smoke test | 通过 |
| 许可证 | 根目录 LICENSE 为 Apache License 2.0，README 有入口 | 通过 |
| 版本历史 | 近期功能按类型、分析、网络、CLI 和文档阶段形成可追踪提交 | 通过 |

## 复核命令

在仓库根目录执行：

    moon version --all
    moon fmt --check
    moon check --deny-warn
    moon check --target all --deny-warn
    moon build
    moon test --deny-warn
    moon test --target native --deny-warn
    moon info
    moon run src/main.mbt -- sim
    moon run src/main.mbt -- benchmark

规模统计可使用 PowerShell：

    $files = Get-ChildItem -Path src -Recurse -File -Filter *.mbt
    ($files | Get-Content | Measure-Object -Line).Lines
    ($files | Where-Object { $_.Name -notmatch '_test\.mbt$' } |
      Get-Content | Measure-Object -Line).Lines

## CI 审阅

.github/workflows/test.yml 使用官方 MoonBit 安装脚本，并在三个操作系统
上执行相同的质量门禁。moon info 后通过 git diff --exit-code 检查生成
接口；native coverage 作为可观察指标输出；benchmark 作为 CLI smoke test
验证计算链路可运行。

## 数据与解释边界

仓库内的 Paracel、Spratly 和 benchmark 节点是可重复的计算夹具，用来验证
算法、数据格式和回归行为。它们不代表经过现场校准的海洋观测数据。实际
研究使用时，应替换为经过质量控制的礁区、海流和生活史参数。
