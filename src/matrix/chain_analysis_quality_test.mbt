///|
/// Boundary tests for distribution propagation and absorbing-state analysis.
test "probability vectors normalize and reject invalid mass" {
  let normalized = normalize_probability_vector([2.0, 1.0, 1.0])
  assert_eq(normalized, [0.5, 0.25, 0.25])
  assert_eq(normalize_probability_vector([-1.0, 2.0]), [0.0, 1.0])
  assert_eq(normalize_probability_vector([]), [])
  assert_eq(distribution_entropy([1.0, 0.0]), 0.0)
  assert_true(distribution_entropy([0.5, 0.5]) > 0.0)
}

///|
test "markov propagation preserves mass and reports dominant state" {
  let mat = @matrix.DispersalMatrix::new(2)
  mat.set(0, 0, 0.75)
  mat.set(0, 1, 0.25)
  mat.set(1, 0, 0.25)
  mat.set(1, 1, 0.75)
  let summary = propagate_distribution(mat, [1.0, 0.0], 2)
  assert_eq(summary.steps, 2)
  assert_true(@types.abs(summary.total_mass - 1.0) < 0.000001)
  assert_eq(summary.max_state, 0)
  assert_true(summary.values[0] > summary.values[1])
  assert_true(row_transition_entropy(mat, 0) > 0.0)
}

///|
test "absorbing profile converges and handles invalid starts" {
  let mat = @matrix.DispersalMatrix::new(3)
  mat.set(0, 0, 0.5)
  mat.set(0, 1, 0.5)
  mat.set(1, 1, 1.0)
  mat.set(2, 2, 1.0)
  let profile = compute_absorption_profile(mat, 0, [1], max_steps=20)
  assert_true(profile.absorbed_mass > 0.99)
  assert_true(profile.absorption_probabilities[0] > 0.99)
  assert_true(profile.expected_steps > 0.0)
  let invalid = compute_absorption_profile(mat, -1, [1], max_steps=4)
  assert_eq(invalid.absorbed_mass, 0.0)
  assert_eq(invalid.unresolved_mass, 0.0)
}

///|
test "stationary and mixing helpers are bounded" {
  let mat = @matrix.DispersalMatrix::new(2)
  mat.set(0, 0, 0.5)
  mat.set(0, 1, 0.5)
  mat.set(1, 0, 0.5)
  mat.set(1, 1, 0.5)
  let stationary = stationary_distribution(mat, iterations=20)
  assert_true(@types.abs(stationary[0] - 0.5) < 0.000001)
  assert_true(@types.abs(stationary[1] - 0.5) < 0.000001)
  assert_true(distribution_distance([1.0, 0.0], stationary) > 0.0)
  assert_true(mixing_time(mat, tolerance=0.01, max_steps=20) >= 1)
  assert_true(expected_hitting_time(mat, 0, 1, max_steps=20) >= 1.0)
}
