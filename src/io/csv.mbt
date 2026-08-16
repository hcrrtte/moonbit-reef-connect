///|
/// Exports DispersalMatrix to CSV formatted string
pub fn export_matrix_csv(mat : @matrix.DispersalMatrix) -> String {
  let sb = StringBuilder::new()
  let n = mat.num_reefs
  // Header: Source,Dest_0,Dest_1,...
  sb.write_string("Source/Dest")
  for j in 0..<n {
    sb.write_string(",Reef_\{j}")
  }
  sb.write_string("\n")

  for i in 0..<n {
    sb.write_string("Reef_\{i}")
    for j in 0..<n {
      sb.write_string(",\{mat.get(i, j)}")
    }
    sb.write_string("\n")
  }
  sb.to_string()
}

///|
/// Exports array of node ecological metrics to CSV table string
pub fn export_metrics_csv(metrics : Array[@network.NodeMetrics]) -> String {
  let sb = StringBuilder::new()
  sb.write_string(
    "Node_ID,In_Degree,Out_Degree,Weighted_In,Weighted_Out,Source_Sink_Ratio,Self_Retention,Closeness,Betweenness,Stepping_Stone\n",
  )
  for m in metrics {
    sb.write_string(
      "\{m.node_idx},\{m.in_degree},\{m.out_degree},\{m.weighted_in_degree},\{m.weighted_out_degree},\{m.source_sink_ratio},\{m.self_retention},\{m.closeness_centrality},\{m.betweenness_centrality},\{m.stepping_stone_index}\n",
    )
  }
  sb.to_string()
}
