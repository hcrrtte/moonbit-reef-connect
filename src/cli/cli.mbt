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
/// Builds the fixed 12-node fixture used by the local benchmark.
///
/// The fixture combines the two deterministic sample regions and one explicit
/// connector node. Spratly IDs are shifted so every transition row has a unique
/// ecological source identifier during settlement accounting.
pub fn generate_benchmark_reefs() -> Array[@types.ReefNode] {
  let reefs = []
  for reef in generate_sample_paracel_reefs() {
    reefs.push(reef)
  }
  for index, reef in generate_sample_spratly_reefs() {
    reefs.push(
      @types.ReefNode::new(
        id=5 + index,
        name=reef.name,
        location=reef.location,
        area_km2=reef.area_km2,
        carrying_capacity=reef.carrying_capacity,
        habitat_quality=reef.habitat_quality,
        substrate_type=reef.substrate_type,
        larval_production=reef.larval_production,
        is_mpa=reef.is_mpa,
        buffer_radius_km=reef.buffer_radius_km,
        substrate=reef.substrate,
        degree_heating_weeks=reef.degree_heating_weeks,
      ),
    )
  }
  reefs.push(
    @types.ReefNode::new(
      id=11,
      name="Benchmark Connector Reef",
      location=@types.Point2D::new(113.35, 13.50),
      area_km2=19.0,
      habitat_quality=0.87,
      substrate_type="HardCoral_Connector",
      larval_production=420000.0,
      buffer_radius_km=4.0,
    ),
  )
  reefs
}

///|
/// Runs the deterministic benchmark workload and returns measured indicators.
pub fn run_benchmark_snapshot() -> @io.BenchmarkSnapshot {
  let reefs = generate_benchmark_reefs()
  let bounds = @types.BoundingBox::new(110.0, 8.0, 116.0, 18.0)
  let flow = @types.FlowField::new(bounds~, nx=20, ny=20, diffusion_coeff=1.0)
  let particles_per_reef = 80
  let replicates = 3
  let base_seed = 20260824
  let config = @simulation.SimulationConfig::new(
    total_duration_days=14.0,
    dt_hours=1.0,
    particles_per_reef~,
  )
  let simulator = @simulation.DispersalSimulator::new(flow~, reefs~, config~)
  let summary = @simulation.run_replicates(simulator, replicates~, base_seed~)
  let first_result = summary.results()[0]
  let mat = @matrix.DispersalMatrix::from_simulation_result(
    first_result, particles_per_reef,
  )
  let matrix_diagnostics = @matrix.validate_transition_matrix(mat)
  let curve = @network.simulate_ordered_failures(reefs, mat, [0, 5, 10, 11])

  let constraints = @mpa.MPAConstraints::new(
    max_protected_area_km2=150.0,
    target_num_mpas=4,
    min_network_coverage=0.2,
  )
  let optimizer = @mpa.MPAOptimizer::new(reefs~, mat~, constraints~)
  let greedy = optimizer.optimize_greedy()
  let genetic = optimizer.optimize_genetic(
    pop_size=12,
    generations=10,
    seed=base_seed,
  )
  let annealed = @mpa.SimulatedAnnealingOptimizer::new(
    optimizer~,
    initial_temp=40.0,
    cooling_rate=0.92,
    max_iterations=30,
  ).optimize(seed=base_seed + 17)
  let frontier = @mpa.compute_pareto_frontier([greedy, genetic, annealed])
  let selected = if frontier.size() > 0 {
    frontier.candidates[0]
  } else {
    greedy
  }
  let portfolio_metrics = @mpa.normalize_candidate(selected, constraints)

  @io.BenchmarkSnapshot::new(
    fixture_name="12-node-reference",
    reef_count=reefs.length(),
    particles_per_reef~,
    replicates~,
    base_seed~,
    mean_settled_rate=summary.settled_rate_interval().mean_value(),
    settled_ci_lower=summary.settled_rate_interval().lower_bound(),
    settled_ci_upper=summary.settled_rate_interval().upper_bound(),
    mean_dead_rate=summary.dead_rate_interval().mean_value(),
    mean_lost_rate=summary.lost_rate_interval().mean_value(),
    matrix_density=matrix_diagnostics.density(),
    matrix_quality=matrix_diagnostics.quality_score(),
    baseline_flux=curve.baseline_flux,
    final_retention=curve.retention_at(curve.steps() - 1),
    robustness_area=curve.area_under_curve(),
    selected_mpas=portfolio_metrics.selected_count,
    protected_area_km2=selected.total_area_km2,
    portfolio_score=selected.network_retention_score,
  )
}

///|
/// Renders the deterministic benchmark as a CI-friendly key/value report.
pub fn run_benchmark_report() -> String {
  @io.format_benchmark_report(run_benchmark_snapshot())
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
    "benchmark" | "bench" => println(run_benchmark_report())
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
      println(
        "  moon run src/main.mbt -- benchmark: Run the deterministic local benchmark",
      )
    }
  }
}
