///|
/// Entrypoint for MoonBit Coral Reef Larval Dispersal & MPA Network Connectivity Analysis
fn main {
  println("=================================================================")
  println(
    "  MoonBit 珊瑚礁幼体扩散与保护区连通性分析系统 (moonbit-reef-connect)",
  )
  println("=================================================================")

  let report = @cli.run_full_analysis_report()
  println(report)

  println(
    "\n[系统提示] 连通性网络计算与 MPA 优先度方案求解完毕。",
  )
}
