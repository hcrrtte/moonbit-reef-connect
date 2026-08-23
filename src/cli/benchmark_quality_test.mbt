///|
/// Tests for the deterministic benchmark fixture and command output.
test "benchmark fixture has a fixed shape and report is computed" {
  let reefs = generate_benchmark_reefs()
  assert_eq(reefs.length(), 12)
  let snapshot = run_benchmark_snapshot()
  assert_eq(snapshot.reef_count, 12)
  assert_eq(snapshot.particles_per_reef, 80)
  assert_eq(snapshot.replicates, 3)
  assert_eq(snapshot.base_seed, 20260824)
  assert_true(snapshot.matrix_density >= 0.0)
  assert_true(snapshot.matrix_density <= 1.0)
  assert_true(snapshot.matrix_quality >= 0.0)
  assert_true(snapshot.matrix_quality <= 1.0)
  assert_true(snapshot.robustness_area >= 0.0)
}

///|
test "benchmark command renders stable headings" {
  let report = run_benchmark_report()
  assert_true(report.contains("reef-connect benchmark"))
  assert_true(report.contains("settled_rate"))
  assert_true(report.contains("matrix_quality"))
  assert_true(report.contains("mpa"))
}
