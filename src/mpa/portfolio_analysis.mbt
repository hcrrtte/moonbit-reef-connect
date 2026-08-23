///|
/// Normalized portfolio indicators used to compare MPA candidates.
pub struct PortfolioMetrics {
  selected_count : Int
  area_utilization : Double
  normalized_score : Double
  coverage_gap : Double
  is_feasible : Bool
} derive(Debug, Eq)

///|
/// Converts raw optimizer output into bounded, comparable indicators.
pub fn normalize_candidate(
  candidate : MPACandidateSet,
  constraints : MPAConstraints,
) -> PortfolioMetrics {
  let area_utilization = if constraints.max_protected_area_km2 > 0.0 {
    let ratio = candidate.total_area_km2 / constraints.max_protected_area_km2
    if ratio < 0.0 {
      0.0
    } else if ratio > 1.0 {
      1.0
    } else {
      ratio
    }
  } else {
    0.0
  }
  let normalized_score = if candidate.fitness_score < 0.0 {
    0.0
  } else if candidate.fitness_score > 1.0 {
    1.0
  } else {
    candidate.fitness_score
  }
  let coverage_gap = if candidate.network_retention_score <
    constraints.min_network_coverage {
    constraints.min_network_coverage - candidate.network_retention_score
  } else {
    0.0
  }
  let is_feasible = candidate.total_area_km2 <=
    constraints.max_protected_area_km2 &&
    coverage_gap == 0.0
  {
    selected_count: candidate.selected_node_indices.length(),
    area_utilization,
    normalized_score,
    coverage_gap,
    is_feasible,
  }
}

///|
/// Set of non-dominated MPA candidates under area, retention, and fitness.
pub struct ParetoFrontier {
  candidates : Array[MPACandidateSet]
} derive(Debug, Eq)

///|
/// Number of non-dominated candidates.
pub fn ParetoFrontier::size(self : ParetoFrontier) -> Int {
  self.candidates.length()
}

///|
fn candidate_dominates(a : MPACandidateSet, b : MPACandidateSet) -> Bool {
  let no_worse = a.total_area_km2 <= b.total_area_km2 &&
    a.network_retention_score >= b.network_retention_score &&
    a.fitness_score >= b.fitness_score
  let strictly_better = a.total_area_km2 < b.total_area_km2 ||
    a.network_retention_score > b.network_retention_score ||
    a.fitness_score > b.fitness_score
  no_worse && strictly_better
}

///|
/// Extracts the Pareto frontier from a finite set of candidate portfolios.
pub fn compute_pareto_frontier(
  candidates : Array[MPACandidateSet],
) -> ParetoFrontier {
  let frontier = []
  for i in 0..<candidates.length() {
    let mut dominated = false
    for j in 0..<candidates.length() {
      if i != j && candidate_dominates(candidates[j], candidates[i]) {
        dominated = true
        break
      }
    }
    if !dominated {
      frontier.push(candidates[i])
    }
  }
  { candidates: frontier }
}

///|
/// Re-evaluates one portfolio as connectivity strengths are scaled.
pub fn compute_portfolio_sensitivity(
  optimizer : MPAOptimizer,
  candidate : MPACandidateSet,
  connectivity_factors : Array[Double],
) -> Array[Double] {
  let n = optimizer.reefs.length()
  let scores = []
  for factor in connectivity_factors {
    let scaled = @matrix.DispersalMatrix::new(n)
    let safe_factor = if factor < 0.0 { 0.0 } else { factor }
    for i in 0..<n {
      for j in 0..<n {
        scaled.set(i, j, optimizer.mat.get(i, j) * safe_factor)
      }
    }
    let scenario = MPAOptimizer::new(
      reefs=optimizer.reefs,
      mat=scaled,
      constraints=optimizer.constraints,
    )
    scores.push(
      scenario.evaluate_portfolio_score(candidate.selected_node_indices),
    )
  }
  scores
}
