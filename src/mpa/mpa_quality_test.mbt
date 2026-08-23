///|
/// Boundary and property tests for MPA portfolio trade-off analysis.
test "candidate normalization reports feasibility and utilization" {
  let constraints = MPAConstraints::new(
    max_protected_area_km2=100.0,
    target_num_mpas=3,
    min_network_coverage=0.4,
  )
  let candidate = MPACandidateSet::new(
    selected_node_indices=[0, 2],
    total_area_km2=40.0,
    network_retention_score=0.8,
    fitness_score=0.75,
  )
  let metrics = normalize_candidate(candidate, constraints)
  assert_true(metrics.is_feasible)
  assert_eq(metrics.selected_count, 2)
  assert_eq(metrics.area_utilization, 0.4)
  assert_eq(metrics.normalized_score, 0.75)
}

///|
test "pareto frontier removes dominated portfolios and handles empty input" {
  let a = MPACandidateSet::new(
    selected_node_indices=[0],
    total_area_km2=10.0,
    network_retention_score=0.4,
    fitness_score=0.4,
  )
  let b = MPACandidateSet::new(
    selected_node_indices=[0, 1],
    total_area_km2=20.0,
    network_retention_score=0.8,
    fitness_score=0.8,
  )
  let dominated = MPACandidateSet::new(
    selected_node_indices=[0, 1, 2],
    total_area_km2=30.0,
    network_retention_score=0.7,
    fitness_score=0.6,
  )
  let frontier = compute_pareto_frontier([a, b, dominated])
  assert_eq(frontier.size(), 2)
  assert_eq(frontier.candidates.length(), 2)
  assert_eq(compute_pareto_frontier([]).size(), 0)
}

///|
test "portfolio sensitivity is deterministic and preserves bounds" {
  let reef = @types.ReefNode::new(
    id=1,
    name="A",
    location=@types.Point2D::new(100.0, 10.0),
    area_km2=10.0,
  )
  let mat = @matrix.DispersalMatrix::new(1)
  mat.set(0, 0, 0.8)
  let optimizer = MPAOptimizer::new(
    reefs=[reef],
    mat~,
    constraints=MPAConstraints::new(max_protected_area_km2=20.0),
  )
  let candidate = optimizer.optimize_greedy()
  let scores = compute_portfolio_sensitivity(optimizer, candidate, [
    0.0, 0.5, 1.0,
  ])
  assert_eq(scores.length(), 3)
  assert_eq(scores[0], 0.0)
  assert_true(scores[1] <= scores[2])
}

///|
test "optimizers return empty candidates for empty or disabled searches" {
  let empty_optimizer = MPAOptimizer::new(
    reefs=[],
    mat=@matrix.DispersalMatrix::new(0),
    constraints=MPAConstraints::new(target_num_mpas=2),
  )
  let greedy = empty_optimizer.optimize_greedy()
  assert_eq(greedy.selected_node_indices.length(), 0)
  assert_eq(greedy.total_area_km2, 0.0)

  let genetic = empty_optimizer.optimize_genetic(pop_size=0, generations=5)
  assert_eq(genetic.selected_node_indices.length(), 0)

  let annealing = SimulatedAnnealingOptimizer::new(
    optimizer=empty_optimizer,
    max_iterations=2,
  ).optimize()
  assert_eq(annealing.selected_node_indices.length(), 0)
}
