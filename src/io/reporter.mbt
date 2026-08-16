///|
/// Generates comprehensive Markdown connectivity & MPA planning executive report
pub fn generate_executive_report(
  reefs : Array[@types.ReefNode],
  mat : @matrix.DispersalMatrix,
  mpa_set : @mpa.MPACandidateSet,
  stress_report : @mpa.NetworkStressReport,
) -> String {
  let sb = StringBuilder::new()
  sb.write_string(
    "# 珊瑚礁幼体扩散与海洋保护区 (MPA) 连通性分析综合评估报告\n\n",
  )
  sb.write_string("## 1. 区域概况与斑块基本信息\n")
  sb.write_string("- **礁区总数**：\{reefs.length()} 块\n")

  let mut total_area = 0.0
  for r in reefs {
    total_area = total_area + r.area_km2
  }
  sb.write_string("- **栖息地总面积**：\{total_area} km²\n\n")

  sb.write_string("### 礁区节点明细表\n")
  sb.write_string(
    "| 节点ID | 名称 | 经度 | 纬度 | 面积 (km²) | 现状保护状态 |\n",
  )
  sb.write_string("|---|---|---|---|---|---|\n")
  for r in reefs {
    let status = if r.is_mpa { "已保护" } else { "未保护" }
    sb.write_string(
      "| \{r.id} | \{r.name} | \{r.location.x} | \{r.location.y} | \{r.area_km2} | \{status} |\n",
    )
  }

  sb.write_string("\n## 2. 幼体扩散转移概率矩阵\n")
  sb.write_string(
    "*(概率值 $P_{ij}$ 代表从源礁区 $i$ 释放的幼体在目的礁区 $j$ 定居的比例)*\n\n",
  )
  sb.write_string(export_matrix_csv(mat))

  sb.write_string("\n## 3. 海洋保护区 (MPA) 优先度选择优化方案\n")
  sb.write_string(
    "- **建议保护区组合节点**：\{to_repr(mpa_set.selected_node_indices)}\n",
  )
  sb.write_string(
    "- **保护区总覆盖面积**：\{mpa_set.total_area_km2} km²\n",
  )
  sb.write_string(
    "- **网络连通性保留得分**：\{mpa_set.network_retention_score}\n\n",
  )

  sb.write_string("## 4. 气候变化扰动与鲁棒性应力测试报告\n")
  sb.write_string(
    "- **基线连通性总通量**：\{stress_report.baseline_connectivity}\n",
  )
  sb.write_string(
    "- **扰动后残留通量**：\{stress_report.disturbed_connectivity}\n",
  )
  sb.write_string(
    "- **连通性保留率**：\{stress_report.retention_ratio * 100.0}%\n",
  )
  sb.write_string(
    "- **关键生态易感跳石斑块**：\{to_repr(stress_report.critical_vulnerable_nodes)}\n",
  )

  sb.to_string()
}
