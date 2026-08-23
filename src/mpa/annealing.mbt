///|
/// Simulated Annealing (SA) Optimizer for Marine Protected Area portfolio design
pub struct SimulatedAnnealingOptimizer {
  optimizer : MPAOptimizer
  initial_temp : Double
  cooling_rate : Double
  max_iterations : Int
} derive(Debug, Eq)

///|
/// Creates SA Optimizer
pub fn SimulatedAnnealingOptimizer::new(
  optimizer~ : MPAOptimizer,
  initial_temp? : Double = 100.0,
  cooling_rate? : Double = 0.95,
  max_iterations? : Int = 100,
) -> SimulatedAnnealingOptimizer {
  { optimizer, initial_temp, cooling_rate, max_iterations }
}

///|
/// Executes Simulated Annealing optimization for MPA candidate selection
pub fn SimulatedAnnealingOptimizer::optimize(
  self : SimulatedAnnealingOptimizer,
  seed? : Int = 999,
) -> MPACandidateSet {
  let reefs = self.optimizer.reefs
  let n = reefs.length()
  if n <= 0 || self.max_iterations <= 0 {
    return MPACandidateSet::new(
      selected_node_indices=[],
      total_area_km2=0.0,
      network_retention_score=0.0,
      fitness_score=0.0,
    )
  }
  let rng = @simulation.RandomGen::new(seed)

  // Initial candidate solution
  let current_solution = Array::make(n, false)
  for i in 0..<n {
    if rng.next_double() < 0.3 {
      current_solution[i] = true
    }
  }

  let get_selected_indices = fn(sol : Array[Bool]) -> Array[Int] {
    let sel = []
    for i in 0..<n {
      if sol[i] {
        sel.push(i)
      }
    }
    sel
  }

  let mut current_score = self.optimizer.evaluate_portfolio_score(
    get_selected_indices(current_solution),
  )
  let best_solution = Array::make(n, false)
  for i in 0..<n {
    best_solution[i] = current_solution[i]
  }
  let mut best_score = current_score

  let mut temp = self.initial_temp

  for _ in 0..<self.max_iterations {
    // Generate neighbor solution by toggling one random reef bit
    let neighbor = Array::make(n, false)
    for i in 0..<n {
      neighbor[i] = current_solution[i]
    }

    let toggle_idx = rng.next_int() % n
    neighbor[toggle_idx] = !neighbor[toggle_idx]

    let neighbor_score = self.optimizer.evaluate_portfolio_score(
      get_selected_indices(neighbor),
    )
    let delta = neighbor_score - current_score

    // Metropolis acceptance criterion: P = exp(delta / T)
    let accept = if delta > 0.0 {
      true
    } else {
      let p = @types.exp(delta / temp)
      rng.next_double() < p
    }

    if accept {
      for i in 0..<n {
        current_solution[i] = neighbor[i]
      }
      current_score = neighbor_score

      if current_score > best_score {
        for i in 0..<n {
          best_solution[i] = current_solution[i]
        }
        best_score = current_score
      }
    }

    temp = temp * self.cooling_rate
  }

  let final_indices = get_selected_indices(best_solution)
  let mut final_area = 0.0
  for idx in final_indices {
    final_area = final_area + reefs[idx].area_km2
  }

  MPACandidateSet::new(
    selected_node_indices=final_indices,
    total_area_km2=final_area,
    network_retention_score=best_score,
    fitness_score=best_score,
  )
}
