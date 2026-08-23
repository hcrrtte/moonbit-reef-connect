///|
/// Boundary tests for simulation diagnostics and deterministic replication.
test "simulation diagnostics expose conserved outcomes" {
  let result = SimulationResult::new(
    total_particles=10,
    settled_count=4,
    dead_count=3,
    lost_count=2,
    num_reefs=1,
    settled_counts=[4],
  )
  let diagnostics = SimulationDiagnostics::from_result(result)
  assert_eq(diagnostics.total_particles(), 10)
  assert_eq(diagnostics.outcome_count(), 9)
  assert_eq(diagnostics.unresolved_count(), 1)
  assert_true(@types.abs(diagnostics.settled_rate() - 0.4) < 0.000001)
  assert_true(result.counts_are_conserved())
}

///|
test "replication summary is reproducible for zero-duration runs" {
  let reef = @types.ReefNode::new(
    id=0,
    name="Replication Reef",
    location=@types.Point2D::new(1.0, 1.0),
    area_km2=5.0,
  )
  let bounds = @types.BoundingBox::new(0.0, 0.0, 2.0, 2.0)
  let flow = @types.FlowField::new(bounds~, nx=2, ny=2)
  let config = SimulationConfig::new(
    total_duration_days=0.0,
    dt_hours=1.0,
    particles_per_reef=2,
  )
  let simulator = DispersalSimulator::new(flow~, reefs=[reef], config~)
  let summary = run_replicates(simulator, replicates=3, base_seed=7)
  assert_eq(summary.replication_count(), 3)
  assert_eq(summary.seeds().length(), 3)
  assert_eq(summary.seeds()[0], 7)
  assert_eq(summary.seeds()[1], 7926)
  assert_eq(summary.seeds()[2], 15845)
  assert_eq(summary.settled_rate_interval().sample_size(), 3)
  assert_true(summary.all_counts_are_conserved())
}

///|
test "zero replication requests return an empty summary" {
  let bounds = @types.BoundingBox::new(0.0, 0.0, 1.0, 1.0)
  let flow = @types.FlowField::new(bounds~, nx=1, ny=1)
  let simulator = DispersalSimulator::new(
    flow~,
    reefs=[],
    config=SimulationConfig::default(),
  )
  let summary = run_replicates(simulator, replicates=0)
  assert_eq(summary.replication_count(), 0)
  assert_eq(summary.seeds().length(), 0)
  assert_eq(summary.settled_rate_interval().sample_size(), 0)
}

///|
test "simulation rejects duplicate reef identifiers without misattribution" {
  let first = @types.ReefNode::new(
    id=3,
    name="Duplicate A",
    location=@types.Point2D::new(0.5, 0.5),
    area_km2=2.0,
  )
  let second = @types.ReefNode::new(
    id=3,
    name="Duplicate B",
    location=@types.Point2D::new(0.6, 0.6),
    area_km2=2.0,
  )
  let bounds = @types.BoundingBox::new(0.0, 0.0, 1.0, 1.0)
  let flow = @types.FlowField::new(bounds~, nx=2, ny=2)
  let config = SimulationConfig::new(
    total_duration_days=0.0,
    dt_hours=1.0,
    particles_per_reef=2,
  )
  let simulator = DispersalSimulator::new(flow~, reefs=[first, second], config~)
  let result = simulator.run()
  assert_eq(result.total_particles, 4)
  assert_eq(result.lost_count, 4)
  assert_eq(result.settled_count, 0)
}
