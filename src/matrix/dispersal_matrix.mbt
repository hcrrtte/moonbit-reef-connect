///|
/// Dense square transition matrix representing larval dispersal probabilities between reef nodes
pub struct DispersalMatrix {
  num_reefs : Int
  values : Array[Double]
} derive(Debug, Eq)

///|
/// Creates an empty N x N dispersal matrix
pub fn DispersalMatrix::new(num_reefs : Int) -> DispersalMatrix {
  let count = num_reefs * num_reefs
  let values = Array::make(count, 0.0)
  { num_reefs, values }
}

///|
/// Gets element at row i (source) and col j (destination)
pub fn DispersalMatrix::get(
  self : DispersalMatrix,
  row : Int,
  col : Int,
) -> Double {
  if row >= 0 && row < self.num_reefs && col >= 0 && col < self.num_reefs {
    self.values[row * self.num_reefs + col]
  } else {
    0.0
  }
}

///|
/// Sets element at row i (source) and col j (destination)
pub fn DispersalMatrix::set(
  self : DispersalMatrix,
  row : Int,
  col : Int,
  val : Double,
) -> Unit {
  if row >= 0 && row < self.num_reefs && col >= 0 && col < self.num_reefs {
    self.values[row * self.num_reefs + col] = val
  }
}

///|
/// Constructs dispersal matrix from simulation tally results
pub fn DispersalMatrix::from_simulation_result(
  res : @simulation.SimulationResult,
  particles_per_reef : Int,
) -> DispersalMatrix {
  let mat = DispersalMatrix::new(res.num_reefs)
  let n = res.num_reefs
  let denom = if particles_per_reef > 0 {
    particles_per_reef.to_double()
  } else {
    1.0
  }

  for i in 0..<n {
    for j in 0..<n {
      let count = res.get_transition_count(i, j)
      mat.set(i, j, count.to_double() / denom)
    }
  }
  mat
}

///|
/// Performs row-normalization (stochastic transition matrix where each row sums to 1.0)
pub fn DispersalMatrix::row_normalize(
  self : DispersalMatrix,
) -> DispersalMatrix {
  let res = DispersalMatrix::new(self.num_reefs)
  let n = self.num_reefs
  for i in 0..<n {
    let mut row_sum = 0.0
    for j in 0..<n {
      row_sum = row_sum + self.get(i, j)
    }
    let scale = if row_sum > 0.0 { 1.0 / row_sum } else { 0.0 }
    for j in 0..<n {
      res.set(i, j, self.get(i, j) * scale)
    }
  }
  res
}

///|
/// Computes local self-retention rate P(i -> i)
pub fn DispersalMatrix::self_retention(
  self : DispersalMatrix,
  idx : Int,
) -> Double {
  self.get(idx, idx)
}

///|
/// Computes local recruitment ratio P(i -> i) / Sum_k P(k -> i)
pub fn DispersalMatrix::local_recruitment(
  self : DispersalMatrix,
  idx : Int,
) -> Double {
  let mut total_inflow = 0.0
  let n = self.num_reefs
  for k in 0..<n {
    total_inflow = total_inflow + self.get(k, idx)
  }
  if total_inflow <= 0.0 {
    0.0
  } else {
    self.get(idx, idx) / total_inflow
  }
}

///|
/// Computes connectivity diversity (Shannon Entropy of larval export distribution for source reef i)
pub fn DispersalMatrix::connectivity_entropy(
  self : DispersalMatrix,
  source_idx : Int,
) -> Double {
  let n = self.num_reefs
  let mut row_sum = 0.0
  for j in 0..<n {
    row_sum = row_sum + self.get(source_idx, j)
  }
  if row_sum <= 0.0 {
    return 0.0
  }

  let mut entropy = 0.0
  for j in 0..<n {
    let p = self.get(source_idx, j) / row_sum
    if p > 0.0 {
      entropy = entropy - p * @types.log10(p)
    }
  }
  entropy
}

///|
/// Multiplies two dispersal matrices A * B
pub fn DispersalMatrix::multiply(
  self : DispersalMatrix,
  other : DispersalMatrix,
) -> DispersalMatrix {
  let n = self.num_reefs
  let res = DispersalMatrix::new(n)
  if other.num_reefs != n {
    return res
  }
  for i in 0..<n {
    for j in 0..<n {
      let mut sum = 0.0
      for k in 0..<n {
        sum = sum + self.get(i, k) * other.get(k, j)
      }
      res.set(i, j, sum)
    }
  }
  res
}

///|
/// Computes matrix power P^k for multi-generational connectivity
pub fn DispersalMatrix::power(
  self : DispersalMatrix,
  k : Int,
) -> DispersalMatrix {
  if k <= 1 {
    return self
  }
  let mut res = self
  for _ in 1..<k {
    res = res.multiply(self)
  }
  res
}

///|
/// Computes dominant eigenvalue via Power Iteration
pub fn DispersalMatrix::dominant_eigenvalue(
  self : DispersalMatrix,
  max_iter? : Int = 50,
) -> Double {
  let n = self.num_reefs
  if n == 0 {
    return 0.0
  }
  let v = Array::make(n, 1.0 / n.to_double())
  let v_next = Array::make(n, 0.0)

  let mut lambda = 1.0
  for _ in 0..<max_iter {
    for i in 0..<n {
      let mut sum = 0.0
      for j in 0..<n {
        sum = sum + self.get(i, j) * v[j]
      }
      v_next[i] = sum
    }

    let mut norm = 0.0
    for i in 0..<n {
      norm = norm + v_next[i] * v_next[i]
    }
    norm = @types.sqrt(norm)

    if norm <= 0.0 {
      return 0.0
    }

    lambda = norm
    for i in 0..<n {
      v[i] = v_next[i] / norm
    }
  }
  lambda
}
