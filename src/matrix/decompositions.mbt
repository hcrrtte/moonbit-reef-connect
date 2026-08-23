///|
/// Result of LU Matrix Decomposition with partial pivoting
pub struct LUDecompositionResult {
  l : DispersalMatrix
  u : DispersalMatrix
  pivot_indices : Array[Int]
} derive(Debug, Eq)

///|
/// Creates LU Result
pub fn LUDecompositionResult::new(
  l~ : DispersalMatrix,
  u~ : DispersalMatrix,
  pivot_indices~ : Array[Int],
) -> LUDecompositionResult {
  { l, u, pivot_indices }
}

///|
/// Solves LU Decomposition PA = L * U for dense connectivity matrix A
pub fn compute_lu_decomposition(mat : DispersalMatrix) -> LUDecompositionResult {
  let n = mat.num_reefs
  let l = DispersalMatrix::new(n)
  let u = DispersalMatrix::new(n)
  let pivots = Array::make(n, 0)
  for i in 0..<n {
    pivots[i] = i
    l.set(i, i, 1.0)
    for j in 0..<n {
      u.set(i, j, mat.get(i, j))
    }
  }

  for i in 0..<n {
    // Partial pivoting
    let mut max_row = i
    let mut max_val = @types.abs(u.get(i, i))
    for k in (i + 1)..<n {
      let val = @types.abs(u.get(k, i))
      if val > max_val {
        max_val = val
        max_row = k
      }
    }

    if max_row != i {
      let tmp_p = pivots[i]
      pivots[i] = pivots[max_row]
      pivots[max_row] = tmp_p

      for j in 0..<n {
        let tmp_u = u.get(i, j)
        u.set(i, j, u.get(max_row, j))
        u.set(max_row, j, tmp_u)

        if j < i {
          let tmp_l = l.get(i, j)
          l.set(i, j, l.get(max_row, j))
          l.set(max_row, j, tmp_l)
        }
      }
    }

    let pivot = u.get(i, i)
    if @types.abs(pivot) > 0.000000000001 {
      for k in (i + 1)..<n {
        let factor = u.get(k, i) / pivot
        l.set(k, i, factor)
        for j in i..<n {
          u.set(k, j, u.get(k, j) - factor * u.get(i, j))
        }
      }
    }
  }

  LUDecompositionResult::new(l~, u~, pivot_indices=pivots)
}

///|
/// Solves linear system A * x = b using LU Decomposition
pub fn solve_linear_system_lu(
  lu : LUDecompositionResult,
  b : Array[Double],
) -> Array[Double] {
  let n = lu.l.num_reefs
  let y = Array::make(n, 0.0)
  let x = Array::make(n, 0.0)

  // Forward substitution L * y = P * b
  for i in 0..<n {
    let p_idx = lu.pivot_indices[i]
    let mut sum = b[p_idx]
    for j in 0..<i {
      sum = sum - lu.l.get(i, j) * y[j]
    }
    y[i] = sum
  }

  // Back substitution U * x = y
  for idx in 0..<n {
    let i = n - 1 - idx
    let mut sum = y[i]
    for j in (i + 1)..<n {
      sum = sum - lu.u.get(i, j) * x[j]
    }
    let diag = lu.u.get(i, i)
    x[i] = if @types.abs(diag) > 0.000000000001 { sum / diag } else { 0.0 }
  }

  x
}
