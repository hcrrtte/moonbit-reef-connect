///|
/// Optimizer for prioritizing Marine Protected Area network design
pub struct MPAOptimizer {
  reefs : Array[@types.ReefNode]
  mat : @matrix.DispersalMatrix
  constraints : MPAConstraints
} derive(Debug, Eq)

///|
/// Creates an MPA optimizer
pub fn MPAOptimizer::new(
  reefs~ : Array[@types.ReefNode],
  mat~ : @matrix.DispersalMatrix,
  constraints~ : MPAConstraints,
) -> MPAOptimizer {
  { reefs, mat, constraints }
}

///|
/// Evaluates connectivity retention score for a given set of protected reef indices
pub fn MPAOptimizer::evaluate_portfolio_score(
  self : MPAOptimizer,
  selected : Array[Int],
) -> Double {
  let n = self.reefs.length()
  let is_protected = Array::make(n, false)
  let mut protected_area = 0.0

  for idx in selected {
    if idx >= 0 && idx < n {
      is_protected[idx] = true
      protected_area = protected_area + self.reefs[idx].area_km2
    }
  }

  let mut retained_flow = 0.0
  for i in 0..<n {
    if is_protected[i] {
      for j in 0..<n {
        if is_protected[j] {
          let flow = self.mat.get(i, j) * self.reefs[i].area_km2
          retained_flow = retained_flow + flow
        }
      }
    }
  }

  let penalty = if protected_area > self.constraints.max_protected_area_km2 {
    (protected_area - self.constraints.max_protected_area_km2) * 100.0
  } else {
    0.0
  }

  retained_flow - penalty
}

///|
/// Executes Greedy Expansion MPA optimization
pub fn MPAOptimizer::optimize_greedy(self : MPAOptimizer) -> MPACandidateSet {
  let n = self.reefs.length()
  if n <= 0 || self.constraints.target_num_mpas <= 0 {
    return MPACandidateSet::new(
      selected_node_indices=[],
      total_area_km2=0.0,
      network_retention_score=0.0,
      fitness_score=0.0,
    )
  }
  let selected = []
  let mut current_area = 0.0

  for _ in 0..<self.constraints.target_num_mpas {
    let mut best_idx = -1
    let mut best_score = -1000000000.0

    for i in 0..<n {
      let mut already_chosen = false
      for s in selected {
        if s == i {
          already_chosen = true
          break
        }
      }

      if !already_chosen {
        let trial_area = current_area + self.reefs[i].area_km2
        if trial_area <= self.constraints.max_protected_area_km2 {
          let trial_set = []
          for s in selected {
            trial_set.push(s)
          }
          trial_set.push(i)

          let score = self.evaluate_portfolio_score(trial_set)
          if score > best_score {
            best_score = score
            best_idx = i
          }
        }
      }
    }

    if best_idx != -1 {
      selected.push(best_idx)
      current_area = current_area + self.reefs[best_idx].area_km2
    } else {
      break
    }
  }

  let final_score = self.evaluate_portfolio_score(selected)
  MPACandidateSet::new(
    selected_node_indices=selected,
    total_area_km2=current_area,
    network_retention_score=final_score,
    fitness_score=final_score,
  )
}

///|
/// Executes Genetic Algorithm (GA) heuristic solver for MPA selection
pub fn MPAOptimizer::optimize_genetic(
  self : MPAOptimizer,
  pop_size? : Int = 30,
  generations? : Int = 50,
  seed? : Int = 1234,
) -> MPACandidateSet {
  let n = self.reefs.length()
  if n <= 0 || pop_size <= 0 || generations <= 0 {
    return MPACandidateSet::new(
      selected_node_indices=[],
      total_area_km2=0.0,
      network_retention_score=0.0,
      fitness_score=0.0,
    )
  }
  let rng = @simulation.RandomGen::new(seed)

  let population = []
  for _ in 0..<pop_size {
    let chrom = Array::make(n, false)
    for i in 0..<n {
      if rng.next_double() < 0.3 {
        chrom[i] = true
      }
    }
    population.push(chrom)
  }

  let fitnesses = Array::make(pop_size, 0.0)

  for _ in 0..<generations {
    for p_idx in 0..<pop_size {
      let chrom = population[p_idx]
      let selected = []
      for i in 0..<n {
        if chrom[i] {
          selected.push(i)
        }
      }
      fitnesses[p_idx] = self.evaluate_portfolio_score(selected)
    }

    let next_gen = []
    let mut best_1 = 0
    let mut best_2 = 0
    for i in 1..<pop_size {
      if fitnesses[i] > fitnesses[best_1] {
        best_2 = best_1
        best_1 = i
      } else if fitnesses[i] > fitnesses[best_2] {
        best_2 = i
      }
    }

    next_gen.push(population[best_1])
    next_gen.push(population[best_2])

    while next_gen.length() < pop_size {
      let p1 = population[best_1]
      let p2 = population[best_2]

      let child = Array::make(n, false)
      let split = rng.next_int() % n
      for i in 0..<n {
        child[i] = if i < split { p1[i] } else { p2[i] }
        if rng.next_double() < 0.1 {
          child[i] = !child[i]
        }
      }
      next_gen.push(child)
    }

    for i in 0..<pop_size {
      population[i] = next_gen[i]
    }
  }

  let mut best_idx = 0
  for p_idx in 0..<pop_size {
    let selected = []
    for i in 0..<n {
      if population[p_idx][i] {
        selected.push(i)
      }
    }
    fitnesses[p_idx] = self.evaluate_portfolio_score(selected)
    if fitnesses[p_idx] > fitnesses[best_idx] {
      best_idx = p_idx
    }
  }

  let final_selected = []
  let mut final_area = 0.0
  for i in 0..<n {
    if population[best_idx][i] {
      final_selected.push(i)
      final_area = final_area + self.reefs[i].area_km2
    }
  }

  let score = fitnesses[best_idx]
  MPACandidateSet::new(
    selected_node_indices=final_selected,
    total_area_km2=final_area,
    network_retention_score=score,
    fitness_score=score,
  )
}
