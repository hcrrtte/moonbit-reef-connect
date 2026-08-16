///|
/// Sample reef dataset generator for Paracel Islands / South China Sea Demonstration
pub fn generate_sample_paracel_reefs() -> Array[@types.ReefNode] {
  let r1 = @types.ReefNode::new(
    id=0,
    name="Paracel Reef Alpha (North)",
    location=@types.Point2D::new(111.2, 16.8),
    area_km2=15.0,
    habitat_quality=0.9,
    is_mpa=false,
    buffer_radius_km=3.5,
  )
  let r2 = @types.ReefNode::new(
    id=1,
    name="Paracel Reef Beta (Central)",
    location=@types.Point2D::new(111.6, 16.5),
    area_km2=22.0,
    habitat_quality=1.0,
    is_mpa=true,
    buffer_radius_km=4.0,
  )
  let r3 = @types.ReefNode::new(
    id=2,
    name="Paracel Reef Gamma (East)",
    location=@types.Point2D::new(112.1, 16.4),
    area_km2=18.0,
    habitat_quality=0.8,
    is_mpa=false,
    buffer_radius_km=3.0,
  )
  let r4 = @types.ReefNode::new(
    id=3,
    name="Paracel Reef Delta (South)",
    location=@types.Point2D::new(111.4, 15.9),
    area_km2=25.0,
    habitat_quality=0.95,
    is_mpa=false,
    buffer_radius_km=4.5,
  )
  [r1, r2, r3, r4]
}

///|
/// Runs full connectivity simulation, MPA optimization, and prints executive report
pub fn run_full_analysis_report() -> String {
  let reefs = generate_sample_paracel_reefs()
  let bounds = @types.BoundingBox::new(110.0, 15.0, 113.0, 18.0)
  let flow = @types.FlowField::generate_coastal_jet(
    bounds~,
    nx=12,
    ny=12,
    jet_speed=0.6,
  )

  let config = @simulation.SimulationConfig::new(
    total_duration_days=15.0,
    dt_hours=1.0,
    particles_per_reef=200,
  )

  let simulator = @simulation.DispersalSimulator::new(flow~, reefs~, config~)
  let sim_result = simulator.run(seed=888)

  let mat = @matrix.DispersalMatrix::from_simulation_result(sim_result, 200)

  let constraints = @mpa.MPAConstraints::new(
    max_protected_area_km2=45.0,
    target_num_mpas=2,
  )

  let optimizer = @mpa.MPAOptimizer::new(reefs~, mat~, constraints~)
  let mpa_set = optimizer.optimize_greedy()

  let tester = @mpa.NetworkStressTester::new(reefs~, mat~)
  let stress_report = tester.simulate_patch_loss([0])

  @io.generate_executive_report(reefs, mat, mpa_set, stress_report)
}

///|
/// Dispatches command line subcommands
pub fn execute_cli_command(cmd : String) -> Unit {
  match cmd {
    "sim" | "run" => {
      let report = run_full_analysis_report()
      println(report)
    }
    "json" => {
      let reefs = generate_sample_paracel_reefs()
      println(@io.export_reefs_json(reefs))
    }
    "csv" => {
      let reefs = generate_sample_paracel_reefs()
      let mat = @matrix.DispersalMatrix::new(reefs.length())
      mat.set(0, 1, 0.4)
      mat.set(1, 2, 0.3)
      println(@io.export_matrix_csv(mat))
    }
    _ => {
      println(
        "MoonBit Coral Reef Larval Dispersal & MPA Connectivity Analysis Library",
      )
      println("Usage:")
      println(
        "  moon run src/main.mbt -- sim    : Execute simulation & generate executive report",
      )
      println(
        "  moon run src/main.mbt -- json   : Export sample reef dataset to JSON",
      )
      println(
        "  moon run src/main.mbt -- csv    : Export transition matrix to CSV",
      )
    }
  }
}
