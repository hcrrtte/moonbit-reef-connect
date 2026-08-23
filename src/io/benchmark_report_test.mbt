///|
/// Tests for the stable, machine-readable benchmark report formatter.
test "benchmark report includes parameters and measured sections" {
  let snapshot = BenchmarkSnapshot::new(
    fixture_name="test-fixture",
    reef_count=12,
    particles_per_reef=80,
    replicates=3,
    base_seed=20260824,
    mean_settled_rate=0.42,
    settled_ci_lower=0.40,
    settled_ci_upper=0.44,
    mean_dead_rate=0.10,
    mean_lost_rate=0.48,
    matrix_density=0.25,
    matrix_quality=0.75,
    baseline_flux=4.2,
    final_retention=0.0,
    robustness_area=2.1,
    selected_mpas=3,
    protected_area_km2=88.0,
    portfolio_score=1.4,
  )
  let report = format_benchmark_report(snapshot)
  assert_true(report.contains("test-fixture"))
  assert_true(report.contains("reef_count"))
  assert_true(report.contains("settled_rate"))
  assert_true(report.contains("robustness_area"))
  assert_true(report.contains("portfolio_score"))
}
