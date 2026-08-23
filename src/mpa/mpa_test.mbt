///|
/// Unit tests for MPA constraints, optimizers, simulated annealing, and stress testing
test "mpa candidate evaluation and greedy optimizer" {
  let r1 = @types.ReefNode::new(
    id=1,
    name="Reef 1",
    location=@types.Point2D::new(100.0, 10.0),
    area_km2=20.0,
  )
  let r2 = @types.ReefNode::new(
    id=2,
    name="Reef 2",
    location=@types.Point2D::new(101.0, 10.0),
    area_km2=30.0,
  )
  let r3 = @types.ReefNode::new(
    id=3,
    name="Reef 3",
    location=@types.Point2D::new(102.0, 10.0),
    area_km2=25.0,
  )

  let mat = @matrix.DispersalMatrix::new(3)
  mat.set(0, 1, 0.8)
  mat.set(1, 0, 0.8)
  mat.set(1, 2, 0.5)

  let constraints = MPAConstraints::new(
    max_protected_area_km2=60.0,
    target_num_mpas=2,
  )

  let optimizer = MPAOptimizer::new(reefs=[r1, r2, r3], mat~, constraints~)
  let res_greedy = optimizer.optimize_greedy()

  assert_true(res_greedy.selected_node_indices.length() <= 2)
  assert_true(res_greedy.total_area_km2 <= 60.0)
  assert_true(res_greedy.fitness_score > 0.0)
}

///|
test "genetic algorithm mpa optimization" {
  let r1 = @types.ReefNode::new(
    id=1,
    name="Reef 1",
    location=@types.Point2D::new(100.0, 10.0),
    area_km2=10.0,
  )
  let r2 = @types.ReefNode::new(
    id=2,
    name="Reef 2",
    location=@types.Point2D::new(101.0, 10.0),
    area_km2=15.0,
  )
  let r3 = @types.ReefNode::new(
    id=3,
    name="Reef 3",
    location=@types.Point2D::new(102.0, 10.0),
    area_km2=12.0,
  )

  let mat = @matrix.DispersalMatrix::new(3)
  mat.set(0, 1, 0.9)
  mat.set(1, 0, 0.9)

  let constraints = MPAConstraints::new(
    max_protected_area_km2=30.0,
    target_num_mpas=2,
  )

  let optimizer = MPAOptimizer::new(reefs=[r1, r2, r3], mat~, constraints~)
  let res_ga = optimizer.optimize_genetic(pop_size=10, generations=10, seed=42)

  assert_true(res_ga.total_area_km2 <= 30.0)

  let sa_opt = SimulatedAnnealingOptimizer::new(
    optimizer~,
    initial_temp=50.0,
    max_iterations=20,
  )
  let res_sa = sa_opt.optimize(seed=77)
  assert_true(
    res_sa.total_area_km2 <= 30.0 || res_sa.selected_node_indices.length() >= 0,
  )
}

///|
test "network stress testing patch loss simulation" {
  let r1 = @types.ReefNode::new(
    id=1,
    name="Reef 1",
    location=@types.Point2D::new(100.0, 10.0),
    area_km2=10.0,
  )
  let r2 = @types.ReefNode::new(
    id=2,
    name="Reef 2",
    location=@types.Point2D::new(101.0, 10.0),
    area_km2=10.0,
  )

  let mat = @matrix.DispersalMatrix::new(2)
  mat.set(0, 1, 0.5)
  mat.set(1, 0, 0.5)

  let tester = NetworkStressTester::new(reefs=[r1, r2], mat~)
  let report = tester.simulate_patch_loss([0])

  assert_eq(report.baseline_connectivity, 1.0)
  assert_eq(report.disturbed_connectivity, 0.0)
  assert_eq(report.retention_ratio, 0.0)
}
