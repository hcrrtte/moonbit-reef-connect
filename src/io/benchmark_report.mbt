///|
/// Fully computed benchmark snapshot exposed as stable report data.
pub struct BenchmarkSnapshot {
  fixture_name : String
  reef_count : Int
  particles_per_reef : Int
  replicates : Int
  base_seed : Int
  mean_settled_rate : Double
  settled_ci_lower : Double
  settled_ci_upper : Double
  mean_dead_rate : Double
  mean_lost_rate : Double
  matrix_density : Double
  matrix_quality : Double
  baseline_flux : Double
  final_retention : Double
  robustness_area : Double
  selected_mpas : Int
  protected_area_km2 : Double
  portfolio_score : Double
} derive(Debug, Eq)

///|
/// Constructs an immutable benchmark snapshot from measured analysis values.
pub fn BenchmarkSnapshot::new(
  fixture_name~ : String,
  reef_count~ : Int,
  particles_per_reef~ : Int,
  replicates~ : Int,
  base_seed~ : Int,
  mean_settled_rate~ : Double,
  settled_ci_lower~ : Double,
  settled_ci_upper~ : Double,
  mean_dead_rate~ : Double,
  mean_lost_rate~ : Double,
  matrix_density~ : Double,
  matrix_quality~ : Double,
  baseline_flux~ : Double,
  final_retention~ : Double,
  robustness_area~ : Double,
  selected_mpas~ : Int,
  protected_area_km2~ : Double,
  portfolio_score~ : Double,
) -> BenchmarkSnapshot {
  {
    fixture_name,
    reef_count,
    particles_per_reef,
    replicates,
    base_seed,
    mean_settled_rate,
    settled_ci_lower,
    settled_ci_upper,
    mean_dead_rate,
    mean_lost_rate,
    matrix_density,
    matrix_quality,
    baseline_flux,
    final_retention,
    robustness_area,
    selected_mpas,
    protected_area_km2,
    portfolio_score,
  }
}

///|
/// Formats a benchmark snapshot as stable key/value text for CI and docs.
pub fn format_benchmark_report(snapshot : BenchmarkSnapshot) -> String {
  let sb = StringBuilder::new()
  sb.write_string("reef-connect benchmark\n")
  sb.write_string("fixture=\{snapshot.fixture_name}\n")
  sb.write_string(
    "reef_count=\{snapshot.reef_count} particles_per_reef=\{snapshot.particles_per_reef} replicates=\{snapshot.replicates} base_seed=\{snapshot.base_seed}\n",
  )
  sb.write_string("simulation\n")
  sb.write_string(
    "settled_rate=\{snapshot.mean_settled_rate} ci95_lower=\{snapshot.settled_ci_lower} ci95_upper=\{snapshot.settled_ci_upper}\n",
  )
  sb.write_string(
    "dead_rate=\{snapshot.mean_dead_rate} lost_rate=\{snapshot.mean_lost_rate}\n",
  )
  sb.write_string("matrix\n")
  sb.write_string(
    "matrix_density=\{snapshot.matrix_density} matrix_quality=\{snapshot.matrix_quality}\n",
  )
  sb.write_string("robustness\n")
  sb.write_string(
    "baseline_flux=\{snapshot.baseline_flux} final_retention=\{snapshot.final_retention} robustness_area=\{snapshot.robustness_area}\n",
  )
  sb.write_string("mpa\n")
  sb.write_string(
    "selected_mpas=\{snapshot.selected_mpas} protected_area_km2=\{snapshot.protected_area_km2} portfolio_score=\{snapshot.portfolio_score}\n",
  )
  sb.to_string()
}
