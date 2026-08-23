///|
/// Probability distribution with diagnostic statistics after a Markov rollout.
pub struct DistributionSummary {
  values : Array[Double]
  total_mass : Double
  entropy : Double
  max_state : Int
  steps : Int
} derive(Debug, Eq)

///|
/// Absorbing-state probabilities and unresolved transient mass.
pub struct AbsorptionProfile {
  absorption_probabilities : Array[Double]
  absorbed_mass : Double
  unresolved_mass : Double
  expected_steps : Double
  steps : Int
} derive(Debug, Eq)

///|
/// Clips negative entries and rescales a vector to unit probability mass.
pub fn normalize_probability_vector(values : Array[Double]) -> Array[Double] {
  let result = Array::make(values.length(), 0.0)
  let mut total = 0.0
  for i, value in values {
    if value > 0.0 {
      result[i] = value
      total = total + value
    }
  }
  if total <= 0.0 {
    return result
  }
  for i in 0..<result.length() {
    result[i] = result[i] / total
  }
  result
}

///|
/// Returns whether a vector is a valid probability distribution.
pub fn is_probability_vector(
  values : Array[Double],
  tolerance? : Double = 0.000001,
) -> Bool {
  let mut total = 0.0
  for value in values {
    if value < -tolerance {
      return false
    }
    total = total + value
  }
  @types.abs(total - 1.0) <= tolerance
}

///|
/// Shannon entropy in natural-log units after probability normalization.
pub fn distribution_entropy(values : Array[Double]) -> Double {
  let normalized = normalize_probability_vector(values)
  let mut result = 0.0
  for probability in normalized {
    if probability > 0.0 {
      result = result - probability * @types.ln(probability)
    }
  }
  result
}

///|
/// Total variation distance between two probability vectors.
pub fn distribution_distance(a : Array[Double], b : Array[Double]) -> Double {
  let n = if a.length() > b.length() { a.length() } else { b.length() }
  let left = normalize_probability_vector(a)
  let right = normalize_probability_vector(b)
  let mut distance = 0.0
  for i in 0..<n {
    let x = if i < left.length() { left[i] } else { 0.0 }
    let y = if i < right.length() { right[i] } else { 0.0 }
    distance = distance + @types.abs(x - y)
  }
  distance / 2.0
}

///|
/// Expected state index under a probability distribution.
pub fn distribution_mean_state(values : Array[Double]) -> Double {
  let normalized = normalize_probability_vector(values)
  let mut result = 0.0
  for i, probability in normalized {
    result = result + i.to_double() * probability
  }
  result
}

///|
/// Variance of state indices under a probability distribution.
pub fn distribution_variance_state(values : Array[Double]) -> Double {
  let normalized = normalize_probability_vector(values)
  let center = distribution_mean_state(normalized)
  let mut result = 0.0
  for i, probability in normalized {
    let delta = i.to_double() - center
    result = result + delta * delta * probability
  }
  result
}

///|
fn normalized_row_value(
  mat : DispersalMatrix,
  row : Int,
  col : Int,
  row_sum : Double,
) -> Double {
  let value = mat.get(row, col)
  if value > 0.0 && row_sum > 0.0 {
    value / row_sum
  } else {
    0.0
  }
}

///|
fn advance_distribution(
  mat : DispersalMatrix,
  distribution : Array[Double],
) -> Array[Double] {
  let n = mat.num_reefs
  let next = Array::make(n, 0.0)
  for row in 0..<n {
    if row >= distribution.length() {
      continue
    }
    let mass = distribution[row]
    if mass <= 0.0 {
      continue
    }
    let mut row_sum = 0.0
    for col in 0..<n {
      let value = mat.get(row, col)
      if value > 0.0 {
        row_sum = row_sum + value
      }
    }
    if row_sum <= 0.0 {
      next[row] = next[row] + mass
    } else {
      for col in 0..<n {
        next[col] = next[col] +
          mass * normalized_row_value(mat, row, col, row_sum)
      }
    }
  }
  next
}

///|
/// Propagates an initial distribution for a fixed number of generations.
pub fn propagate_distribution(
  mat : DispersalMatrix,
  initial : Array[Double],
  steps : Int,
) -> DistributionSummary {
  let n = mat.num_reefs
  let seed = Array::make(n, 0.0)
  for i in 0..<n {
    if i < initial.length() && initial[i] > 0.0 {
      seed[i] = initial[i]
    }
  }
  let mut distribution = normalize_probability_vector(seed)
  let iterations = if steps > 0 { steps } else { 0 }
  for _ in 0..<iterations {
    distribution = normalize_probability_vector(
      advance_distribution(mat, distribution),
    )
  }
  let mut max_state = -1
  let mut max_value = -1.0
  for i, value in distribution {
    if value > max_value {
      max_state = i
      max_value = value
    }
  }
  let mut total_mass = 0.0
  for value in distribution {
    total_mass = total_mass + value
  }
  {
    values: distribution,
    total_mass,
    entropy: distribution_entropy(distribution),
    max_state,
    steps: iterations,
  }
}

///|
fn mark_absorbing_states(n : Int, absorbing_states : Array[Int]) -> Array[Bool] {
  let result = Array::make(n, false)
  for state in absorbing_states {
    if state >= 0 && state < n {
      result[state] = true
    }
  }
  result
}

///|
fn find_absorbing_position(absorbing_states : Array[Int], state : Int) -> Int {
  for i, absorbing_state in absorbing_states {
    if absorbing_state == state {
      return i
    }
  }
  -1
}

///|
fn distribution_mass(values : Array[Double]) -> Double {
  let mut total = 0.0
  for value in values {
    if value > 0.0 {
      total = total + value
    }
  }
  total
}

///|
/// Estimates absorption probabilities by iterating transient mass.
pub fn compute_absorption_profile(
  mat : DispersalMatrix,
  start_state : Int,
  absorbing_states : Array[Int],
  max_steps? : Int = 100,
) -> AbsorptionProfile {
  let n = mat.num_reefs
  let probabilities = Array::make(absorbing_states.length(), 0.0)
  if start_state < 0 || start_state >= n {
    return {
      absorption_probabilities: probabilities,
      absorbed_mass: 0.0,
      unresolved_mass: 0.0,
      expected_steps: 0.0,
      steps: 0,
    }
  }
  let absorbing = mark_absorbing_states(n, absorbing_states)
  let start_position = find_absorbing_position(absorbing_states, start_state)
  if start_position >= 0 {
    probabilities[start_position] = 1.0
    return {
      absorption_probabilities: probabilities,
      absorbed_mass: 1.0,
      unresolved_mass: 0.0,
      expected_steps: 0.0,
      steps: 0,
    }
  }

  let transient = Array::make(n, 0.0)
  transient[start_state] = 1.0
  let limit = if max_steps > 0 { max_steps } else { 0 }
  let mut expected_steps = 0.0
  let mut performed = 0
  for _ in 0..<limit {
    let active_mass = distribution_mass(transient)
    if active_mass <= 0.000000000001 {
      break
    }
    expected_steps = expected_steps + active_mass
    let next = advance_distribution(mat, transient)
    for state in 0..<n {
      if absorbing[state] {
        let position = find_absorbing_position(absorbing_states, state)
        if position >= 0 {
          probabilities[position] = probabilities[position] + next[state]
        }
      }
    }
    for state in 0..<n {
      if absorbing[state] {
        transient[state] = 0.0
      } else {
        transient[state] = next[state]
      }
    }
    performed = performed + 1
  }
  let absorbed = distribution_mass(probabilities)
  let unresolved = distribution_mass(transient)
  {
    absorption_probabilities: probabilities,
    absorbed_mass: absorbed,
    unresolved_mass: unresolved,
    expected_steps,
    steps: performed,
  }
}

///|
/// Iterates a row-normalized chain toward a stationary distribution.
pub fn stationary_distribution(
  mat : DispersalMatrix,
  iterations? : Int = 100,
) -> Array[Double] {
  let n = mat.num_reefs
  if n <= 0 {
    return []
  }
  let initial = Array::make(n, 1.0 / n.to_double())
  let summary = propagate_distribution(
    mat,
    initial,
    if iterations > 0 {
      iterations
    } else {
      0
    },
  )
  summary.values
}

///|
/// Finds the first step at which all basis distributions are close to stationarity.
pub fn mixing_time(
  mat : DispersalMatrix,
  tolerance? : Double = 0.001,
  max_steps? : Int = 100,
) -> Int {
  let n = mat.num_reefs
  if n <= 0 {
    return 0
  }
  let limit = if max_steps > 0 { max_steps } else { 0 }
  let stationary = stationary_distribution(mat, iterations=limit)
  for step in 1..<(limit + 1) {
    let mut worst = 0.0
    for start in 0..<n {
      let initial = Array::make(n, 0.0)
      initial[start] = 1.0
      let result = propagate_distribution(mat, initial, step)
      let distance = distribution_distance(result.values, stationary)
      if distance > worst {
        worst = distance
      }
    }
    if worst <= tolerance {
      return step
    }
  }
  limit
}

///|
/// Estimates the expected number of transitions required to reach a target.
pub fn expected_hitting_time(
  mat : DispersalMatrix,
  start_state : Int,
  target_state : Int,
  max_steps? : Int = 100,
) -> Double {
  if start_state == target_state && start_state >= 0 {
    return 0.0
  }
  let profile = compute_absorption_profile(
    mat,
    start_state,
    [target_state],
    max_steps~,
  )
  profile.expected_steps
}

///|
/// Entropy of one transition row after ignoring negative numerical noise.
pub fn row_transition_entropy(mat : DispersalMatrix, row : Int) -> Double {
  if row < 0 || row >= mat.num_reefs {
    return 0.0
  }
  let values = Array::make(mat.num_reefs, 0.0)
  for col in 0..<mat.num_reefs {
    let value = mat.get(row, col)
    if value > 0.0 {
      values[col] = value
    }
  }
  distribution_entropy(values)
}

///|
/// Mean transition entropy across all matrix rows.
pub fn mean_transition_entropy(mat : DispersalMatrix) -> Double {
  if mat.num_reefs <= 0 {
    return 0.0
  }
  let mut total = 0.0
  for row in 0..<mat.num_reefs {
    total = total + row_transition_entropy(mat, row)
  }
  total / mat.num_reefs.to_double()
}

///|
/// Computes the probability mass exported into each destination in one step.
pub fn exported_distribution(
  mat : DispersalMatrix,
  source_distribution : Array[Double],
) -> Array[Double] {
  let normalized = normalize_probability_vector(source_distribution)
  normalize_probability_vector(advance_distribution(mat, normalized))
}

///|
/// Returns the mass still outside a selected set of absorbing states.
pub fn unresolved_mass_after(
  mat : DispersalMatrix,
  start_state : Int,
  absorbing_states : Array[Int],
  steps : Int,
) -> Double {
  compute_absorption_profile(
    mat,
    start_state,
    absorbing_states,
    max_steps=steps,
  ).unresolved_mass
}
