///|
/// Quality summary for a dense dispersal transition matrix.
pub struct MatrixDiagnostics {
  dimension : Int
  negative_count : Int
  non_finite_count : Int
  invalid_row_count : Int
  max_row_sum_error : Double
  non_zero_count : Int
  active_row_count : Int
  non_negative : Bool
  row_stochastic : Bool
} derive(Debug, Eq)

///|
/// Checks non-negativity, row sums, density, and active-row coverage.
pub fn validate_transition_matrix(
  mat : DispersalMatrix,
  tolerance? : Double = 0.000001,
) -> MatrixDiagnostics {
  let n = mat.num_reefs
  let mut negative_count = 0
  let mut non_finite_count = 0
  let mut invalid_rows = 0
  let mut non_zero_count = 0
  let mut active_row_count = 0
  let mut max_error = 0.0
  for row in 0..<n {
    let mut row_sum = 0.0
    let mut row_has_negative = false
    let mut row_has_non_finite = false
    for col in 0..<n {
      let value = mat.get(row, col)
      if value.is_nan() || value.is_inf() {
        non_finite_count = non_finite_count + 1
        row_has_non_finite = true
      } else {
        row_sum = row_sum + value
        if value < 0.0 {
          negative_count = negative_count + 1
          row_has_negative = true
        }
        if @types.abs(value) > tolerance {
          non_zero_count = non_zero_count + 1
        }
      }
    }
    let error = @types.abs(row_sum - 1.0)
    if error > max_error {
      max_error = error
    }
    if row_sum > tolerance {
      active_row_count = active_row_count + 1
    }
    if row_has_negative || row_has_non_finite || error > tolerance {
      invalid_rows = invalid_rows + 1
    }
  }
  {
    dimension: n,
    negative_count,
    non_finite_count,
    invalid_row_count: invalid_rows,
    max_row_sum_error: max_error,
    non_zero_count,
    active_row_count,
    non_negative: negative_count == 0,
    row_stochastic: invalid_rows == 0,
  }
}

///|
/// Returns the matrix dimension.
pub fn MatrixDiagnostics::dimension(self : MatrixDiagnostics) -> Int {
  self.dimension
}

///|
/// Returns the count of negative entries.
pub fn MatrixDiagnostics::negative_count(self : MatrixDiagnostics) -> Int {
  self.negative_count
}

///|
/// Returns the count of NaN or infinite entries.
pub fn MatrixDiagnostics::non_finite_count(self : MatrixDiagnostics) -> Int {
  self.non_finite_count
}

///|
/// Returns the count of rows outside the stochastic tolerance.
pub fn MatrixDiagnostics::invalid_row_count(self : MatrixDiagnostics) -> Int {
  self.invalid_row_count
}

///|
/// Returns the largest absolute row-sum error.
pub fn MatrixDiagnostics::max_row_sum_error(self : MatrixDiagnostics) -> Double {
  self.max_row_sum_error
}

///|
/// Returns the fraction of cells above the tolerance.
pub fn MatrixDiagnostics::density(self : MatrixDiagnostics) -> Double {
  let cells = self.dimension * self.dimension
  if cells <= 0 {
    0.0
  } else {
    self.non_zero_count.to_double() / cells.to_double()
  }
}

///|
/// Returns the fraction of rows with positive total outgoing mass.
pub fn MatrixDiagnostics::coverage(self : MatrixDiagnostics) -> Double {
  if self.dimension <= 0 {
    0.0
  } else {
    self.active_row_count.to_double() / self.dimension.to_double()
  }
}

///|
/// Returns whether all entries are non-negative.
pub fn MatrixDiagnostics::is_non_negative(self : MatrixDiagnostics) -> Bool {
  self.non_negative && self.non_finite_count == 0
}

///|
/// Returns whether every row is stochastic within tolerance.
pub fn MatrixDiagnostics::is_row_stochastic(self : MatrixDiagnostics) -> Bool {
  self.row_stochastic
}

///|
/// Returns whether the matrix is non-negative and row-stochastic.
pub fn MatrixDiagnostics::is_valid(self : MatrixDiagnostics) -> Bool {
  self.non_negative && self.non_finite_count == 0 && self.row_stochastic
}

///|
/// Returns a bounded quality score for dashboards and benchmark comparisons.
pub fn MatrixDiagnostics::quality_score(self : MatrixDiagnostics) -> Double {
  if self.dimension <= 0 {
    return 1.0
  }
  let cells = (self.dimension * self.dimension).to_double()
  let invalid_cells = self.negative_count + self.non_finite_count
  let non_negative_score = 1.0 - invalid_cells.to_double() / cells
  let row_score = self.coverage()
  let score = (non_negative_score + row_score) / 2.0
  if score < 0.0 {
    0.0
  } else if score > 1.0 {
    1.0
  } else {
    score
  }
}

///|
fn identity_matrix(n : Int) -> DispersalMatrix {
  let result = DispersalMatrix::new(if n > 0 { n } else { 0 })
  for i in 0..<result.num_reefs {
    result.set(i, i, 1.0)
  }
  result
}

///|
/// Computes P^generations without mutating the input. Zero or negative generations mean identity.
pub fn propagate_generations(
  mat : DispersalMatrix,
  generations : Int,
) -> DispersalMatrix {
  if generations <= 0 {
    identity_matrix(mat.num_reefs)
  } else if generations == 1 {
    mat
  } else {
    mat.power(generations)
  }
}
