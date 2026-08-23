///|
/// Sample reef dataset generator for Paracel Islands (西沙群岛)
pub fn generate_sample_paracel_reefs() -> Array[@types.ReefNode] {
  let r1 = @types.ReefNode::new(
    id=0,
    name="Paracel North Reef (永兴岛礁区)",
    location=@types.Point2D::new(112.33, 16.83),
    area_km2=18.5,
    habitat_quality=0.92,
    substrate_type="HardCoral_Acropora",
    is_mpa=true,
    buffer_radius_km=4.0,
  )
  let r2 = @types.ReefNode::new(
    id=1,
    name="Paracel Central Lagoon (七连屿礁区)",
    location=@types.Point2D::new(112.38, 16.92),
    area_km2=24.0,
    habitat_quality=0.95,
    substrate_type="HardCoral_Porites",
    is_mpa=false,
    buffer_radius_km=4.5,
  )
  let r3 = @types.ReefNode::new(
    id=2,
    name="Paracel Crescent Group (晋卿岛-甘泉岛礁区)",
    location=@types.Point2D::new(111.62, 16.47),
    area_km2=32.0,
    habitat_quality=0.88,
    substrate_type="HardCoral_Pocillopora",
    is_mpa=false,
    buffer_radius_km=5.0,
  )
  let r4 = @types.ReefNode::new(
    id=3,
    name="Paracel Discovery Reef (浪花礁)",
    location=@types.Point2D::new(112.45, 16.05),
    area_km2=28.0,
    habitat_quality=0.85,
    substrate_type="HardCoral_Favia",
    is_mpa=false,
    buffer_radius_km=4.0,
  )
  let r5 = @types.ReefNode::new(
    id=4,
    name="Paracel Lincoln Island (东岛礁区)",
    location=@types.Point2D::new(112.73, 16.67),
    area_km2=21.0,
    habitat_quality=0.90,
    substrate_type="HardCoral_Acropora",
    is_mpa=true,
    buffer_radius_km=4.2,
  )
  [r1, r2, r3, r4, r5]
}

///|
/// Sample reef dataset generator for Spratly Archipelago (南沙群岛)
pub fn generate_sample_spratly_reefs() -> Array[@types.ReefNode] {
  let r1 = @types.ReefNode::new(
    id=0,
    name="Spratly Taiping Island (太平岛礁盘)",
    location=@types.Point2D::new(114.37, 10.37),
    area_km2=42.0,
    habitat_quality=0.96,
    is_mpa=true,
    buffer_radius_km=6.0,
  )
  let r2 = @types.ReefNode::new(
    id=1,
    name="Spratly Fiery Cross Reef (永暑礁)",
    location=@types.Point2D::new(112.88, 9.62),
    area_km2=55.0,
    habitat_quality=0.90,
    is_mpa=false,
    buffer_radius_km=7.0,
  )
  let r3 = @types.ReefNode::new(
    id=2,
    name="Spratly Mischief Reef (美济礁)",
    location=@types.Point2D::new(115.53, 9.90),
    area_km2=48.0,
    habitat_quality=0.92,
    is_mpa=false,
    buffer_radius_km=6.5,
  )
  let r4 = @types.ReefNode::new(
    id=3,
    name="Spratly Subi Reef (渚碧礁)",
    location=@types.Point2D::new(114.08, 10.92),
    area_km2=36.0,
    habitat_quality=0.88,
    is_mpa=false,
    buffer_radius_km=5.5,
  )
  let r5 = @types.ReefNode::new(
    id=4,
    name="Spratly Cuarteron Reef (华阳礁)",
    location=@types.Point2D::new(112.85, 8.87),
    area_km2=26.0,
    habitat_quality=0.86,
    is_mpa=false,
    buffer_radius_km=4.8,
  )
  let r6 = @types.ReefNode::new(
    id=5,
    name="Spratly Gaven Reefs (南熏礁)",
    location=@types.Point2D::new(114.22, 10.22),
    area_km2=22.0,
    habitat_quality=0.89,
    is_mpa=false,
    buffer_radius_km=4.5,
  )
  [r1, r2, r3, r4, r5, r6]
}

///|
/// Runs full connectivity simulation, MPA optimization, and prints executive report
pub fn run_full_analysis_report() -> String {
  let reefs = generate_sample_paracel_reefs()
  let bounds = @types.BoundingBox::new(111.0, 15.5, 113.5, 17.5)
  let flow = @types.FlowField::generate_coastal_jet(
    bounds~,
    nx=15,
    ny=15,
    jet_speed=0.8,
  )

  let config = @simulation.SimulationConfig::new(
    total_duration_days=20.0,
    dt_hours=1.0,
    particles_per_reef=300,
  )

  let simulator = @simulation.DispersalSimulator::new(flow~, reefs~, config~)
  let sim_result = simulator.run(seed=888)

  let mat = @matrix.DispersalMatrix::from_simulation_result(sim_result, 300)

  let constraints = @mpa.MPAConstraints::new(
    max_protected_area_km2=60.0,
    target_num_mpas=3,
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
    "geojson" => {
      let reefs = generate_sample_paracel_reefs()
      println(@io.export_reefs_geojson(reefs))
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
        "  moon run src/main.mbt -- sim      : Execute simulation & generate executive report",
      )
      println(
        "  moon run src/main.mbt -- json     : Export sample reef dataset to JSON",
      )
      println(
        "  moon run src/main.mbt -- geojson  : Export sample reef dataset to GeoJSON",
      )
      println(
        "  moon run src/main.mbt -- csv      : Export transition matrix to CSV",
      )
    }
  }
}
