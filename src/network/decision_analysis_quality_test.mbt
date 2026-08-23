///|
/// Boundary tests for network decision support metrics.
test "decision profiles expose bounded risk and stable ranking" {
  let reefs = [
    @types.ReefNode::new(
      id=0,
      name="A",
      location=@types.Point2D::new(0.0, 0.0),
      area_km2=5.0,
    ),
    @types.ReefNode::new(
      id=1,
      name="B",
      location=@types.Point2D::new(0.1, 0.0),
      area_km2=5.0,
    ),
    @types.ReefNode::new(
      id=2,
      name="C",
      location=@types.Point2D::new(0.2, 0.0),
      area_km2=5.0,
    ),
  ]
  let mat = @matrix.DispersalMatrix::new(3)
  mat.set(0, 1, 0.8)
  mat.set(1, 2, 0.6)
  mat.set(2, 0, 0.4)
  let profiles = compute_node_risk_profiles(reefs, mat)
  assert_eq(profiles.length(), 3)
  assert_true(profiles[0].risk_score() >= 0.0)
  assert_true(profiles[0].risk_score() <= 1.0)
  let ranking = rank_intervention_indices(profiles, 3)
  assert_eq(ranking.length(), 3)
  assert_eq(rank_intervention_indices(profiles, -1).length(), 0)
}

///|
test "monitoring allocation handles zero budget and caps" {
  let profiles = [
    NodeRiskProfile::new(
      node_index=0,
      risk_score=0.9,
      influence=0.7,
      isolation=0.2,
    ),
    NodeRiskProfile::new(
      node_index=1,
      risk_score=0.4,
      influence=0.3,
      isolation=0.8,
    ),
  ]
  let zero = allocate_monitoring_effort(profiles, 0.0)
  assert_eq(zero[0], 0.0)
  assert_eq(zero[1], 0.0)
  let allocation = allocate_monitoring_effort_with_caps(
    profiles,
    100.0,
    minimum_hours=10.0,
    maximum_hours=60.0,
  )
  assert_true(allocation[0] <= 60.0)
  assert_true(allocation[1] <= 60.0)
  assert_true(allocation[0] >= 10.0)
  assert_true(allocation[1] >= 10.0)
}

///|
test "network decision delta clamps retention and quality" {
  let baseline = @matrix.DispersalMatrix::new(2)
  baseline.set(0, 1, 1.0)
  baseline.set(1, 0, 1.0)
  let observed = @matrix.DispersalMatrix::new(2)
  observed.set(0, 1, 0.5)
  let delta = compare_network_observations(baseline, observed)
  assert_true(delta.retention_ratio() >= 0.0)
  assert_true(delta.retention_ratio() <= 1.0)
  assert_true(delta.flux_delta() < 0.0)
}

///|
test "empty decision inputs return empty stable values" {
  let empty = compute_node_risk_profiles([], @matrix.DispersalMatrix::new(0))
  assert_eq(empty.length(), 0)
  assert_eq(rank_intervention_indices(empty, 5).length(), 0)
  assert_eq(allocate_monitoring_effort(empty, 10.0).length(), 0)
}
