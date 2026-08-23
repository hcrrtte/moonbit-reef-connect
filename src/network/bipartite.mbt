///|
/// Bipartite Source-Sink projection network model
pub struct BipartiteReefProjection {
  source_nodes : Array[Int]
  sink_nodes : Array[Int]
  bipartite_matrix : @matrix.DispersalMatrix
} derive(Debug, Eq)

///|
/// Creates Bipartite Projection
pub fn BipartiteReefProjection::new(
  source_nodes~ : Array[Int],
  sink_nodes~ : Array[Int],
  bipartite_matrix~ : @matrix.DispersalMatrix,
) -> BipartiteReefProjection {
  { source_nodes, sink_nodes, bipartite_matrix }
}

///|
/// Extracts bipartite source-sink graph projection from general dispersal matrix
pub fn extract_bipartite_projection(
  mat : @matrix.DispersalMatrix,
  source_indices : Array[Int],
  sink_indices : Array[Int],
) -> BipartiteReefProjection {
  let num_sources = source_indices.length()
  let num_sinks = sink_indices.length()
  let max_dim = if num_sources > num_sinks { num_sources } else { num_sinks }
  let bip_mat = @matrix.DispersalMatrix::new(max_dim)

  for i in 0..<num_sources {
    for j in 0..<num_sinks {
      let src = source_indices[i]
      let snk = sink_indices[j]
      let weight = mat.get(src, snk)
      bip_mat.set(i, j, weight)
    }
  }

  BipartiteReefProjection::new(
    source_nodes=source_indices,
    sink_nodes=sink_indices,
    bipartite_matrix=bip_mat,
  )
}
