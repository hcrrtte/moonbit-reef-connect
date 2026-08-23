///|
/// Tests for network observation summaries and disturbance deltas.
test "network observation summary ranks sources and sinks" {
  let reefs = [
    @types.ReefNode::new(
      id=1,
      name="A",
      location=@types.Point2D::new(100.0, 10.0),
      area_km2=5.0,
    ),
    @types.ReefNode::new(
      id=2,
      name="B",
      location=@types.Point2D::new(101.0, 10.0),
      area_km2=5.0,
    ),
    @types.ReefNode::new(
      id=3,
      name="C",
      location=@types.Point2D::new(102.0, 10.0),
      area_km2=5.0,
    ),
  ]
  let mat = @matrix.DispersalMatrix::new(3)
  mat.set(0, 1, 0.8)
  mat.set(0, 2, 0.2)
  mat.set(1, 0, 0.4)
  mat.set(2, 0, 0.6)
  let graph = ReefGraph::from_dispersal_matrix(reefs, mat, threshold=0.1)
  let report = summarize_network(graph, mat)
  assert_eq(report.node_count, 3)
  assert_eq(report.edge_count, 4)
  assert_true(report.density > 0.4)
  assert_eq(rank_source_indices(mat)[0], 0)
  assert_eq(rank_sink_indices(mat)[0], 0)
  assert_eq(top_sources(mat, 2).length(), 2)
  assert_true(mean_nonzero_edge_weight(mat) > 0.0)
  assert_eq(edge_weight_quantile(mat, 0.0), 0.2)
  assert_eq(normalized_source_scores(mat)[0], 1.0)
}

///|
test "network delta handles empty and zero-flux matrices" {
  let empty = @matrix.DispersalMatrix::new(0)
  let summary = summarize_network(ReefGraph::new([]), empty)
  assert_eq(summary.node_count, 0)
  assert_eq(summary.edge_count, 0)
  assert_eq(summary.density, 0.0)
  let delta = compare_networks(empty, empty)
  assert_eq(delta.retention_ratio, 0.0)
  assert_eq(network_conservation_error(empty), 0.0)
}
