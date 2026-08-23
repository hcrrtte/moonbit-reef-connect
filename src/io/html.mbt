///|
/// Generates standalone interactive HTML5 / SVG connectivity dashboard
pub fn generate_html_dashboard(
  reefs : Array[@types.ReefNode],
  mat : @matrix.DispersalMatrix,
  mpa_set : @mpa.MPACandidateSet,
) -> String {
  let sb = StringBuilder::new()
  sb.write_string("<!DOCTYPE html>\n")
  sb.write_string("<html>\n<head>\n")
  sb.write_string("<meta charset=\"utf-8\">\n")
  sb.write_string(
    "<title>MoonBit 珊瑚礁幼体扩散与 MPA 连通性分析仪表盘</title>\n",
  )
  sb.write_string("<style>\n")
  sb.write_string(
    "body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; margin: 20px; background: #f8fafc; color: #1e293b; }\n",
  )
  sb.write_string(
    ".card { background: white; border-radius: 8px; padding: 20px; margin-bottom: 20px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }\n",
  )
  sb.write_string("h1, h2 { color: #0f172a; }\n")
  sb.write_string(
    "table { width: 100%; border-collapse: collapse; margin-top: 10px; }\n",
  )
  sb.write_string(
    "th, td { padding: 10px; text-align: left; border-bottom: 1px solid #e2e8f0; }\n",
  )
  sb.write_string("th { background: #f1f5f9; }\n")
  sb.write_string(
    ".badge { background: #0284c7; color: white; padding: 4px 8px; border-radius: 4px; font-size: 0.85em; }\n",
  )
  sb.write_string("</style>\n</head>\n<body>\n")

  sb.write_string("<div class=\"card\">\n")
  sb.write_string(
    "<h1>🌊 MoonBit 珊瑚礁幼体扩散与 MPA 连通性分析仪表盘</h1>\n",
  )
  sb.write_string(
    "<p>基于物理海流场、浮游幼体生活史特征 (PLD/死亡率) 与蒙特卡洛粒子扩散模拟。</p>\n",
  )
  sb.write_string("</div>\n")

  sb.write_string("<div class=\"card\">\n")
  sb.write_string(
    "<h2>1. 礁区斑块列表 (矩阵维度: \{mat.num_reefs} x \{mat.num_reefs})</h2>\n",
  )
  sb.write_string(
    "<table>\n<thead><tr><th>ID</th><th>礁区名称</th><th>经度</th><th>纬度</th><th>面积 (km²)</th><th>保护区状态</th></tr></thead>\n<tbody>\n",
  )
  for r in reefs {
    let status = if r.is_mpa {
      "<span class=\"badge\">MPA已保护</span>"
    } else {
      "未保护"
    }
    sb.write_string(
      "<tr><td>\{r.id}</td><td>\{r.name}</td><td>\{r.location.x}</td><td>\{r.location.y}</td><td>\{r.area_km2}</td><td>\{status}</td></tr>\n",
    )
  }
  sb.write_string("</tbody>\n</table>\n</div>\n")

  sb.write_string("<div class=\"card\">\n")
  sb.write_string("<h2>2. 海洋保护区 (MPA) 求解方案</h2>\n")
  sb.write_string(
    "<p><strong>建议选址节点 ID</strong>: \{Repr(mpa_set.selected_node_indices)}</p>\n",
  )
  sb.write_string(
    "<p><strong>总保护面积</strong>: \{mpa_set.total_area_km2} km²</p>\n",
  )
  sb.write_string(
    "<p><strong>连通性保留得分</strong>: \{mpa_set.network_retention_score}</p>\n",
  )
  sb.write_string("</div>\n")

  sb.write_string("</body>\n</html>\n")
  sb.to_string()
}
