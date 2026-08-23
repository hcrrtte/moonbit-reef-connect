///|
/// Boundary tests for transition matrix quality diagnostics.
test "matrix diagnostics distinguish valid and invalid rows" {
  let valid = DispersalMatrix::new(2)
  valid.set(0, 0, 0.25)
  valid.set(0, 1, 0.75)
  valid.set(1, 0, 0.5)
  valid.set(1, 1, 0.5)
  let valid_report = validate_transition_matrix(valid)
  assert_true(valid_report.is_non_negative())
  assert_true(valid_report.is_row_stochastic())
  assert_true(valid_report.is_valid())
  assert_true(@types.abs(valid_report.density() - 1.0) < 0.000001)

  let invalid = DispersalMatrix::new(2)
  invalid.set(0, 0, 1.2)
  invalid.set(0, 1, -0.2)
  let invalid_report = validate_transition_matrix(invalid)
  assert_false(invalid_report.is_non_negative())
  assert_false(invalid_report.is_row_stochastic())
  assert_false(invalid_report.is_valid())
  assert_eq(invalid_report.negative_count(), 1)
  assert_eq(invalid_report.invalid_row_count(), 2)
}

///|
test "matrix diagnostics handle empty and sparse matrices" {
  let empty = DispersalMatrix::new(0)
  let empty_report = validate_transition_matrix(empty)
  assert_true(empty_report.is_valid())
  assert_true(@types.abs(empty_report.density() - 0.0) < 0.000001)
  assert_eq(empty_report.dimension(), 0)

  let sparse = DispersalMatrix::new(3)
  sparse.set(0, 2, 0.5)
  let sparse_report = validate_transition_matrix(sparse)
  assert_true(sparse_report.coverage() > 0.0)
  assert_true(sparse_report.density() < 1.0)
  assert_true(sparse_report.quality_score() >= 0.0)
  assert_true(sparse_report.quality_score() <= 1.0)
}

///|
test "matrix diagnostics reject non-finite transition entries" {
  let nan_matrix = DispersalMatrix::new(1)
  nan_matrix.set(0, 0, 0.0 / 0.0)
  let nan_report = validate_transition_matrix(nan_matrix)
  assert_false(nan_report.is_valid())
  assert_eq(nan_report.non_finite_count(), 1)

  let inf_matrix = DispersalMatrix::new(1)
  inf_matrix.set(0, 0, 1.0 / 0.0)
  let inf_report = validate_transition_matrix(inf_matrix)
  assert_false(inf_report.is_valid())
  assert_eq(inf_report.non_finite_count(), 1)
}

///|
test "multi-generation propagation uses matrix powers and identity at zero" {
  let transition = DispersalMatrix::new(2)
  transition.set(0, 0, 0.5)
  transition.set(0, 1, 0.5)
  transition.set(1, 1, 1.0)

  let two_generations = propagate_generations(transition, 2)
  assert_true(@types.abs(two_generations.get(0, 0) - 0.25) < 0.000001)
  assert_true(@types.abs(two_generations.get(0, 1) - 0.75) < 0.000001)
  assert_true(@types.abs(two_generations.get(1, 1) - 1.0) < 0.000001)

  let identity = propagate_generations(transition, 0)
  assert_true(@types.abs(identity.get(0, 0) - 1.0) < 0.000001)
  assert_true(@types.abs(identity.get(0, 1) - 0.0) < 0.000001)
}
