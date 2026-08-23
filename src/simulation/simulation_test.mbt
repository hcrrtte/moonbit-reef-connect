///|
/// Unit tests for physical particle simulation, settlement engine, ensemble simulator, and heatmaps
test "random generator consistency" {
  let rng1 = RandomGen::new(1234)
  let rng2 = RandomGen::new(1234)

  assert_eq(rng1.next_int(), rng2.next_int())
  assert_true(@types.abs(rng1.next_double() - rng2.next_double()) < 0.000001)
}

///|
test "particle rk4 step" {
  let box = @types.BoundingBox::new(100.0, 10.0, 120.0, 20.0)
  let flow = @types.FlowField::generate_coastal_jet(bounds=box, nx=10, ny=10)
  let traits = @types.LarvalTraits::acropora_default()
  let p = Particle::new(
    id=1,
    source_reef_id=10,
    location=@types.Point2D::new(110.0, 15.0),
    traits~,
  )

  let rng = RandomGen::new(42)
  p.step_rk4(flow, 1.0, rng)

  assert_eq(p.age_hours, 1.0)
  assert_true(p.location.x != 110.0 || p.location.y != 15.0)
}

///|
test "settlement engine evaluation" {
  let reef1 = @types.ReefNode::new(
    id=1,
    name="Reef A",
    location=@types.Point2D::new(110.0, 15.0),
    area_km2=10.0,
    buffer_radius_km=5.0,
  )
  let reefs = [reef1]
  let engine = SettlementEngine::new(reefs)

  let traits = @types.LarvalTraits::acropora_default()
  let p = Particle::new(
    id=1,
    source_reef_id=1,
    location=@types.Point2D::new(110.01, 15.01),
    traits~,
  )
  p.set_age_hours(24.0 * 10.0)

  let rng = RandomGen::new(99)
  engine.evaluate(p, rng)

  match p.state {
    Settled(dest_id) => assert_eq(dest_id, 1)
    _ => ()
  }
}

///|
test "full dispersal simulation run" {
  let box = @types.BoundingBox::new(100.0, 10.0, 120.0, 20.0)
  let flow = @types.FlowField::generate_coastal_jet(bounds=box, nx=8, ny=8)

  let r1 = @types.ReefNode::new(
    id=1,
    name="Reef 1",
    location=@types.Point2D::new(105.0, 15.0),
    area_km2=5.0,
    buffer_radius_km=4.0,
  )
  let r2 = @types.ReefNode::new(
    id=2,
    name="Reef 2",
    location=@types.Point2D::new(112.0, 15.0),
    area_km2=5.0,
    buffer_radius_km=4.0,
  )

  let config = SimulationConfig::new(
    total_duration_days=10.0,
    dt_hours=2.0,
    particles_per_reef=50,
  )

  let sim = DispersalSimulator::new(flow~, reefs=[r1, r2], config~)
  let result = sim.run(seed=101)

  assert_eq(result.total_particles, 100)
  assert_true(
    result.settled_count + result.dead_count + result.lost_count <= 100,
  )

  let ens_sim = EnsembleSimulator::new(
    flow_scenarios=[flow],
    reefs=[r1, r2],
    config~,
  )
  let ens_res = ens_sim.run_ensemble(base_seed=200)
  assert_eq(ens_res.total_particles, 100)

  let heatmap = DispersalHeatmap::new(box, 10, 10)
  heatmap.add_particle_position(@types.Point2D::new(110.0, 15.0))
  assert_true(heatmap.density[0] >= 0.0)
}
