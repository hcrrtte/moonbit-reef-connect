///|
/// Boundary and property tests for path, reachability, and robustness analysis.
test "weighted path chooses the shortest reachable route" {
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
  let graph = ReefGraph::new(reefs)
  graph.add_edge(0, 1, 0.8, 10.0)
  graph.add_edge(1, 2, 0.8, 10.0)
  graph.add_edge(0, 2, 0.2, 30.0)

  let route = compute_weighted_path(graph, 0, 2)
  assert_true(route.reachable)
  assert_eq(route.path, [0, 1, 2])
  assert_eq(route.hop_count(), 2)
  assert_eq(route.total_distance_km, 20.0)

  let missing = compute_weighted_path(graph, 2, 0)
  assert_false(missing.reachable)
  assert_eq(missing.path.length(), 0)
}

///|
test "reachability handles invalid roots and hop limits" {
  let graph = ReefGraph::new([])
  let empty = compute_reachability(graph, 0)
  assert_eq(empty.total_nodes, 0)
  assert_eq(empty.reachable_count, 0)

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
  let graph2 = ReefGraph::new(reefs)
  graph2.add_edge(0, 1, 0.5, 1.0)
  graph2.add_edge(1, 2, 0.5, 1.0)
  let one_hop = compute_reachability(graph2, 0, max_hops=1)
  assert_eq(one_hop.reachable_count, 2)
  assert_eq(one_hop.max_hops, 1)
  let invalid = compute_reachability(graph2, -1)
  assert_eq(invalid.reachable_count, 0)
}

///|
test "ordered failures produce a bounded robustness curve" {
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
  mat.set(0, 1, 0.4)
  mat.set(1, 2, 0.6)
  mat.set(2, 0, 0.2)
  let curve = simulate_ordered_failures(reefs, mat, [0, 1, 2])
  assert_eq(curve.steps(), 4)
  assert_eq(curve.removed_nodes, [0, 1, 2])
  assert_eq(curve.retention_ratios[0], 1.0)
  assert_true(curve.retention_ratios[3] >= 0.0)
  assert_true(curve.retention_ratios[3] <= 1.0)
  assert_true(curve.area_under_curve() >= 0.0)
}
