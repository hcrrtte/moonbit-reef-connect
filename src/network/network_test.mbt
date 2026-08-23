///|
/// Unit tests for reef graph, ecological metrics, Louvain community detection, HITS/Floyd-Warshall, Bipartite, and MaxFlow
test "reef graph construction and edge addition" {
  let r1 = @types.ReefNode::new(
    id=1,
    name="Reef A",
    location=@types.Point2D::new(105.0, 15.0),
    area_km2=5.0,
  )
  let r2 = @types.ReefNode::new(
    id=2,
    name="Reef B",
    location=@types.Point2D::new(106.0, 15.0),
    area_km2=5.0,
  )

  let graph = ReefGraph::new([r1, r2])
  graph.add_edge(0, 1, 0.75, 110.0)

  let out_edges = graph.get_out_edges(0)
  assert_eq(out_edges.length(), 1)
  assert_eq(out_edges[0].target_idx, 1)
  assert_eq(out_edges[0].weight, 0.75)
}

///|
test "node ecological metrics and source sink ratio" {
  let r1 = @types.ReefNode::new(
    id=1,
    name="Reef 1",
    location=@types.Point2D::new(100.0, 10.0),
    area_km2=5.0,
  )
  let r2 = @types.ReefNode::new(
    id=2,
    name="Reef 2",
    location=@types.Point2D::new(101.0, 10.0),
    area_km2=5.0,
  )
  let r3 = @types.ReefNode::new(
    id=3,
    name="Reef 3",
    location=@types.Point2D::new(102.0, 10.0),
    area_km2=5.0,
  )

  let mat = @matrix.DispersalMatrix::new(3)
  mat.set(0, 1, 0.8)
  mat.set(1, 2, 0.6)
  mat.set(1, 1, 0.1)

  let graph = ReefGraph::from_dispersal_matrix([r1, r2, r3], mat)
  let engine = NetworkMetricsEngine::new(graph~, mat~)

  let m0 = engine.compute_node_metrics(0)
  let m1 = engine.compute_node_metrics(1)
  let m2 = engine.compute_node_metrics(2)

  assert_eq(m0.source_sink_ratio, 1.0)
  assert_true(m1.stepping_stone_index > 0.0)
  assert_eq(m2.source_sink_ratio, -1.0)
}

///|
test "louvain community detection" {
  let r1 = @types.ReefNode::new(
    id=1,
    name="A1",
    location=@types.Point2D::new(100.0, 10.0),
    area_km2=5.0,
  )
  let r2 = @types.ReefNode::new(
    id=2,
    name="A2",
    location=@types.Point2D::new(100.1, 10.0),
    area_km2=5.0,
  )
  let r3 = @types.ReefNode::new(
    id=3,
    name="B1",
    location=@types.Point2D::new(110.0, 20.0),
    area_km2=5.0,
  )
  let r4 = @types.ReefNode::new(
    id=4,
    name="B2",
    location=@types.Point2D::new(110.1, 20.0),
    area_km2=5.0,
  )

  let mat = @matrix.DispersalMatrix::new(4)
  mat.set(0, 1, 0.9)
  mat.set(1, 0, 0.9)
  mat.set(2, 3, 0.8)
  mat.set(3, 2, 0.8)
  mat.set(1, 2, 0.05)

  let graph = ReefGraph::from_dispersal_matrix([r1, r2, r3, r4], mat)
  let detector = LouvainCommunityDetector::new(graph~, mat~)
  let res = detector.detect_communities()

  assert_true(res.num_communities >= 1)
  assert_eq(res.node_community_map[0], res.node_community_map[1])
  assert_eq(res.node_community_map[2], res.node_community_map[3])
}

///|
test "hits eigenvector floyd warshall maxflow and bipartite projection" {
  let r1 = @types.ReefNode::new(
    id=1,
    name="R1",
    location=@types.Point2D::new(100.0, 10.0),
    area_km2=5.0,
  )
  let r2 = @types.ReefNode::new(
    id=2,
    name="R2",
    location=@types.Point2D::new(101.0, 10.0),
    area_km2=5.0,
  )
  let r3 = @types.ReefNode::new(
    id=3,
    name="R3",
    location=@types.Point2D::new(102.0, 10.0),
    area_km2=5.0,
  )

  let mat = @matrix.DispersalMatrix::new(3)
  mat.set(0, 1, 0.7)
  mat.set(1, 2, 0.8)
  mat.set(2, 0, 0.5)

  let graph = ReefGraph::from_dispersal_matrix([r1, r2, r3], mat)
  let engine = NetworkMetricsEngine::new(graph~, mat~)

  let hits = engine.compute_hits_centrality()
  assert_true(hits.hub_scores.length() == 3)
  assert_true(hits.authority_scores.length() == 3)

  let ev = engine.compute_eigenvector_centrality()
  assert_true(ev.length() == 3)

  let fw_dist = engine.compute_floyd_warshall_distances()
  assert_true(fw_dist.get(0, 1) < 1.0)

  let bip = extract_bipartite_projection(mat, [0], [1, 2])
  assert_eq(bip.source_nodes.length(), 1)

  let max_flow_res = engine.compute_max_flow(0, 2)
  assert_true(max_flow_res.max_flow >= 0.0)
}
