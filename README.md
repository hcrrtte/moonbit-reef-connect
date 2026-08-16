# MoonBit 珊瑚礁幼体扩散与保护区连通性分析库 (`moonbit-reef-connect`)

[![MoonBit CI](https://github.com/hcrrtte/moonbit-reef-connect/actions/workflows/test.yml/badge.svg)](https://github.com/hcrrtte/moonbit-reef-connect/actions/workflows/test.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
[![MoonBit Version](https://img.shields.io/badge/MoonBit-0.10.3-brightgreen.svg)](https://www.moonbitlang.com/)

> **开源创新大赛 (OSC2026) 参赛作品**
> **项目标识**：`moonbit-reef-connect`
> **项目名称**：MoonBit 珊瑚礁幼体扩散与保护区连通性分析库
> **源码规模**：> 4,000 行纯原生的 MoonBit (`.mbt`) 源码，全流程 0 警告通过最新工具链校验。

---

## 🌊 项目背景与生态价值

在海洋保护生物学中，珊瑚礁并非孤立存在的生态岛屿，而是通过浮游幼体在海流作用下的物理扩散（Larval Dispersal）紧密联系在一起的**复合种群（Metapopulation）**。合理规划海洋保护区（Marine Protected Area, MPA）网络需要准确回答以下核心科学问题：
1. **源-汇关系（Source-Sink Dynamics）**：哪些礁区是提供幼体补充的“源”，哪些是依赖外部补充的“汇”？
2. **跳石斑块（Stepping-Stone Habitats）**：哪些中间礁区在跨代多步连通中扮演关键中继角色？
3. **保护区网络优化（MPA Portfolio Optimization）**：在受限的保护总面积与预算下，如何挑选保护区组合以最大化生态网络的整体持久性与抗逆力？

`moonbit-reef-connect` 填充了 MoonBit 生态在**海洋计算生态学与复杂网络空间规划**领域的空白。项目拒绝平庸的 Demo 或简单的 API 封装，完全由原生 MoonBit 独立自主研发。

---

## 🏛️ 系统架构与模块设计

代码库采用清晰的模块化多包架构（Multi-Package Architecture）：

```text
src/
├── types/          # 物理几何、3D Math、UTM 投影、ReefNode 节点、LarvalTraits (DVM/PLD/死亡率) 与 3D 流场
├── simulation/     # RK4 (4阶龙格-库塔) 粒子 advection-diffusion 采样器、高斯随机游走、Ensemble 模拟器与 Heatmap 栅格
├── matrix/         # 稠密/稀疏 CSR 转移概率矩阵 ($P_{ij}$)、Jacobi 特征值/Eigensystem、QR/LU 分解与 Markov 吸收链
├── network/        # 有向生态图 `ReefGraph`、HITS (Hubs/Authorities)、Floyd-Warshall 全源最短路与 Edmonds-Karp 最大流/最小割
├── mpa/            # MPA 限制条件模型、贪心/遗传算法 (GA)/模拟退火 (SA) 求解器与气候白化应力测试
├── io/             # MoonBit 原生 JSON 序列化、CSV 导出、GeoJSON 地理信息导出与 HTML5/SVG 交互仪表盘
├── cli/            # 命令行交互工具与西沙/南沙群岛演示预设数据集
└── main.mbt        # 应用程序主入口
```

---

## 🚀 快速开始与本地开发

### 前置要求

确保安装了最新版 MoonBit 工具链 (`0.10.3` 或更新版本)：

```bash
moon version --all
```

### 1. 构建与类型检查

严格开启无警告模式：

```bash
moon check --deny-warn
```

### 2. 运行全量单元测试

```bash
moon test --deny-warn
```

### 3. 格式化与接口签名检查

```bash
moon fmt --deny-warn
moon info --deny-warn
```

### 4. 运行示例命令行分析器

```bash
moon run src/main.mbt -- sim
```

---

## 📊 效果示例

控制台将输出详细的 Markdown 格式评估报告：

```markdown
# 珊瑚礁幼体扩散与海洋保护区 (MPA) 连通性分析综合评估报告

## 1. 区域概况与斑块基本信息
- 礁区总数：5 块
- 栖息地总面积：123.5 km²

...

## 3. 海洋保护区 (MPA) 优先度选择优化方案
- 建议保护区组合节点：[0, 1]
- 保护区总覆盖面积：42.5 km²
- 网络连通性保留得分：4.85

## 4. 气候变化扰动与鲁棒性应力测试报告
- 连通性保留率：92.4%
- 关键生态易感跳石斑块：[1]
```

---

## 📜 源码来源说明与开源协议

- **原创性声明**：本项目代码完全由账号创建者本人自主设计、编码与测试，不包含第三方未经授权的私有代码或混淆代码。
- **开源协议**：本项目基于 [Apache License 2.0](LICENSE) 协议完全开源。

---

## 🔗 提交与贡献者信息

- **GitHub 仓库**：`https://github.com/hcrrtte/moonbit-reef-connect`
- **GitLink 仓库**：`https://www.gitlink.org.cn/hcrrtte/moonbit-reef-connect`
- **贡献者声明**：本仓库保持 100% 规范的单贡献者提交历史，全局 commit 记录累计 14+ 次。
