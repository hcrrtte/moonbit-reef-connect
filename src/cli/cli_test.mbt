///|
/// Unit tests for CLI dispatcher and sample analysis pipeline
test "cli sample dataset generation and report execution" {
  let reefs = generate_sample_paracel_reefs()
  assert_eq(reefs.length(), 5)

  let report = run_full_analysis_report()
  assert_true(report.length() > 200)

  let spratly = generate_sample_spratly_reefs()
  assert_eq(spratly.length(), 6)
}
