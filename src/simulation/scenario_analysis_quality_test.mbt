///|
/// Boundary tests for reusable simulation scenario analysis.
test "scenario grid normalizes invalid controls and preserves order" {
  let specs = scenario_grid(["baseline", "stress"], [14.0, -1.0], [20, 0], [
    7, 8,
  ])
  assert_eq(specs.length(), 2)
  assert_true(specs[0].is_valid())
  assert_true(specs[1].duration_days() > 0.0)
  assert_true(specs[1].particles_per_reef() > 0)
  assert_eq(specs[1].seed(), 8)
}

///|
test "scenario run returns conserved outcome and per-source rates" {
  let reef = @types.ReefNode::new(
    id=1,
    name="Scenario Reef",
    location=@types.Point2D::new(0.5, 0.5),
    area_km2=5.0,
  )
  let bounds = @types.BoundingBox::new(0.0, 0.0, 1.0, 1.0)
  let flow = @types.FlowField::new(bounds~, nx=2, ny=2)
  let spec = SimulationScenario::new(
    label="zero-duration",
    duration_days=0.0,
    dt_hours=1.0,
    particles_per_reef=3,
    seed=11,
  )
  let outcome = run_scenario(spec, flow, [reef])
  assert_eq(outcome.total_particles(), 3)
  assert_true(outcome.is_conserved())
  assert_eq(outcome.source_settlement_rates().length(), 1)
  assert_true(outcome.unresolved_rate() >= 0.0)
}

///|
test "scenario comparison ranks the strongest settled rate" {
  let first = ScenarioOutcome::from_rates(
    label="first",
    total_particles=100,
    settled_rate=0.2,
    dead_rate=0.3,
    lost_rate=0.1,
    unresolved_rate=0.4,
    source_rates=[0.2],
  )
  let second = ScenarioOutcome::from_rates(
    label="second",
    total_particles=100,
    settled_rate=0.8,
    dead_rate=0.1,
    lost_rate=0.1,
    unresolved_rate=0.0,
    source_rates=[0.8],
  )
  let comparison = compare_scenarios([first, second])
  assert_eq(comparison.best_index(), 1)
  assert_eq(comparison.worst_index(), 0)
  assert_true(comparison.settled_rate_spread() > 0.5)
  assert_eq(comparison.ranking()[0], 1)
}

///|
test "empty scenario comparisons are safe" {
  let comparison = compare_scenarios([])
  assert_eq(comparison.best_index(), -1)
  assert_eq(comparison.worst_index(), -1)
  assert_eq(comparison.ranking().length(), 0)
  assert_eq(comparison.mean_settled_rate(), 0.0)
}
