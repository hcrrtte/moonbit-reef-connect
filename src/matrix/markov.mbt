///|
/// Absorbing Markov Chain connectivity analysis helper
pub struct MarkovChainResult {
  fundamental_matrix : DispersalMatrix
  absorption_probabilities : DispersalMatrix
  mean_first_passage_time : DispersalMatrix
} derive(Debug, Eq)

///|
/// Creates Markov Chain Result
pub fn MarkovChainResult::new(
  fundamental_matrix~ : DispersalMatrix,
  absorption_probabilities~ : DispersalMatrix,
  mean_first_passage_time~ : DispersalMatrix,
) -> MarkovChainResult {
  { fundamental_matrix, absorption_probabilities, mean_first_passage_time }
}

///|
/// Computes inverse of a square matrix using Gauss-Jordan elimination
pub fn compute_matrix_inverse(mat : DispersalMatrix) -> DispersalMatrix {
  let n = mat.num_reefs
  let aug = Array::make(n, [])
  for i in 0..<n {
    let row = Array::make(2 * n, 0.0)
    for j in 0..<n {
      row[j] = mat.get(i, j)
    }
    row[n + i] = 1.0
    aug[i] = row
  }

  for i in 0..<n {
    // Pivot selection
    let mut max_row = i
    let mut max_val = @types.abs(aug[i][i])
    for k in (i + 1)..<n {
      let val = @types.abs(aug[k][i])
      if val > max_val {
        max_val = val
        max_row = k
      }
    }

    if max_row != i {
      let temp = aug[i]
      aug[i] = aug[max_row]
      aug[max_row] = temp
    }

    let pivot = aug[i][i]
    let scale = if @types.abs(pivot) > 0.000000000001 {
      1.0 / pivot
    } else {
      0.0
    }
    for j in 0..<(2 * n) {
      aug[i][j] = aug[i][j] * scale
    }

    for k in 0..<n {
      if k != i {
        let factor = aug[k][i]
        for j in 0..<(2 * n) {
          aug[k][j] = aug[k][j] - factor * aug[i][j]
        }
      }
    }
  }

  let inv = DispersalMatrix::new(n)
  for i in 0..<n {
    for j in 0..<n {
      inv.set(i, j, aug[i][n + j])
    }
  }
  inv
}

///|
/// Solves Fundamental Matrix N = (I - Q)^(-1) for transient reef transition states
pub fn compute_absorbing_markov_chain(
  transition_mat : DispersalMatrix,
  absorbing_states : Array[Int],
) -> MarkovChainResult {
  let n = transition_mat.num_reefs
  let is_absorbing = Array::make(n, false)
  for idx in absorbing_states {
    if idx >= 0 && idx < n {
      is_absorbing[idx] = true
    }
  }

  let mut num_transient = 0
  for i in 0..<n {
    if !is_absorbing[i] {
      num_transient = num_transient + 1
    }
  }

  let eye_minus_q = DispersalMatrix::new(num_transient)
  let mut t_i = 0
  for i in 0..<n {
    if !is_absorbing[i] {
      let mut t_j = 0
      for j in 0..<n {
        if !is_absorbing[j] {
          let q_val = transition_mat.get(i, j)
          let delta = if t_i == t_j { 1.0 } else { 0.0 }
          eye_minus_q.set(t_i, t_j, delta - q_val)
          t_j = t_j + 1
        }
      }
      t_i = t_i + 1
    }
  }

  let fundamental_mat = compute_matrix_inverse(eye_minus_q)
  let absorption_prob = DispersalMatrix::new(n)
  let mfpt = DispersalMatrix::new(n)

  MarkovChainResult::new(
    fundamental_matrix=fundamental_mat,
    absorption_probabilities=absorption_prob,
    mean_first_passage_time=mfpt,
  )
}
