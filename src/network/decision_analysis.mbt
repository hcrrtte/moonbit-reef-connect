///|
/// Bounded decision profile for one reef node in a connectivity network.
///
/// The profile separates influence from isolation so a monitoring plan can
/// distinguish important hubs from vulnerable peripheral patches.
pub struct NodeRiskProfile {
  node_index : Int
  risk_score : Double
  influence : Double
  isolation : Double
} derive(Debug, Eq)

///|
/// Constructs a bounded node risk profile.
pub fn NodeRiskProfile::new(
  node_index~ : Int,
  risk_score~ : Double,
  influence~ : Double,
  isolation~ : Double,
) -> NodeRiskProfile {
  {
    node_index,
    risk_score: clamp_unit(risk_score),
    influence: clamp_unit(influence),
    isolation: clamp_unit(isolation),
  }
}

///|
/// Returns the source row index represented by the profile.
pub fn NodeRiskProfile::node_index(self : NodeRiskProfile) -> Int {
  self.node_index
}

///|
/// Returns the combined intervention risk score.
pub fn NodeRiskProfile::risk_score(self : NodeRiskProfile) -> Double {
  self.risk_score
}

///|
/// Returns the normalized flow influence score.
pub fn NodeRiskProfile::influence(self : NodeRiskProfile) -> Double {
  self.influence
}

///|
/// Returns the normalized isolation score.
pub fn NodeRiskProfile::isolation(self : NodeRiskProfile) -> Double {
  self.isolation
}

///|
/// Returns a bounded delta between two network matrix observations.
pub fn NetworkDelta::flux_delta(self : NetworkDelta) -> Double {
  self.observed_flux - self.baseline_flux
}

///|
/// Returns the baseline positive transition flux.
pub fn NetworkDelta::baseline_flux(self : NetworkDelta) -> Double {
  self.baseline_flux
}

///|
/// Returns the observed positive transition flux.
pub fn NetworkDelta::observed_flux(self : NetworkDelta) -> Double {
  self.observed_flux
}

///|
/// Returns observed flux divided by baseline flux, clamped to [0, 1].
pub fn NetworkDelta::retention_ratio(self : NetworkDelta) -> Double {
  self.retention_ratio
}

///|
/// Returns the change in directed edge density.
pub fn NetworkDelta::density_delta(self : NetworkDelta) -> Double {
  self.density_delta
}

///|
/// Returns the change in transition-matrix quality score.
pub fn NetworkDelta::quality_delta(self : NetworkDelta) -> Double {
  self.quality_delta
}

///|
fn clamp_unit(value : Double) -> Double {
  if value < 0.0 {
    0.0
  } else if value > 1.0 {
    1.0
  } else {
    value
  }
}

///|
fn safe_positive(value : Double) -> Double {
  if value > 0.0 {
    value
  } else {
    0.0
  }
}

///|
fn max_double(a : Double, b : Double) -> Double {
  if a > b {
    a
  } else {
    b
  }
}

///|
/// Converts network centrality and topology into bounded intervention risk.
pub fn compute_node_risk_profiles(
  reefs : Array[@types.ReefNode],
  mat : @matrix.DispersalMatrix,
) -> Array[NodeRiskProfile] {
  let n = reefs.length()
  if n == 0 {
    return []
  }
  let graph = ReefGraph::from_dispersal_matrix(reefs, mat)
  let engine = NetworkMetricsEngine::new(graph~, mat~)
  let profiles = []
  let influence_values = Array::make(n, 0.0)
  for i in 0..<n {
    let metrics = engine.compute_node_metrics(i)
    influence_values[i] = safe_positive(metrics.weighted_in_degree) +
      safe_positive(metrics.weighted_out_degree)
  }
  let mut max_influence = 0.0
  for value in influence_values {
    if value > max_influence {
      max_influence = value
    }
  }
  for i in 0..<n {
    let metrics = engine.compute_node_metrics(i)
    let influence = if max_influence > 0.0 {
      influence_values[i] / max_influence
    } else {
      0.0
    }
    let connectivity = clamp_unit(
      metrics.weighted_in_degree + metrics.weighted_out_degree,
    )
    let isolation = clamp_unit(1.0 - connectivity)
    let centrality_risk = clamp_unit(
      metrics.betweenness_centrality * 0.35 +
      metrics.stepping_stone_index * 0.25 +
      metrics.pagerank_centrality * 0.2 +
      @types.abs(metrics.source_sink_ratio) * 0.2,
    )
    let risk = clamp_unit(
      centrality_risk * 0.5 + influence * 0.25 + isolation * 0.25,
    )
    profiles.push(
      NodeRiskProfile::new(
        node_index=i,
        risk_score=risk,
        influence~,
        isolation~,
      ),
    )
  }
  profiles
}

///|
/// Ranks profiles by risk, preserving input order for equal scores.
pub fn rank_intervention_indices(
  profiles : Array[NodeRiskProfile],
  limit : Int,
) -> Array[Int] {
  if limit <= 0 {
    return []
  }
  let ranked = []
  for profile in profiles {
    ranked.push(profile.node_index)
  }
  for i in 1..<ranked.length() {
    let current = ranked[i]
    let current_score = profile_score(profiles, current)
    let mut j = i - 1
    while j >= 0 && profile_score(profiles, ranked[j]) < current_score {
      ranked[j + 1] = ranked[j]
      j = j - 1
    }
    ranked[j + 1] = current
  }
  let count = if limit < ranked.length() { limit } else { ranked.length() }
  let result = []
  for i in 0..<count {
    result.push(ranked[i])
  }
  result
}

///|
fn profile_score(profiles : Array[NodeRiskProfile], node_index : Int) -> Double {
  for profile in profiles {
    if profile.node_index == node_index {
      return profile.risk_score
    }
  }
  0.0
}

///|
/// Returns a risk-weighted allocation that spends all positive budget.
pub fn allocate_monitoring_effort(
  profiles : Array[NodeRiskProfile],
  total_hours : Double,
) -> Array[Double] {
  let allocation = Array::make(profiles.length(), 0.0)
  if profiles.length() == 0 || total_hours <= 0.0 {
    return allocation
  }
  let mut weight_total = 0.0
  let weights = Array::make(profiles.length(), 0.0)
  for i in 0..<profiles.length() {
    let weight = max_double(profiles[i].risk_score, profiles[i].isolation * 0.5)
    weights[i] = weight
    weight_total = weight_total + weight
  }
  if weight_total <= 0.0 {
    let equal = total_hours / profiles.length().to_double()
    for i in 0..<allocation.length() {
      allocation[i] = equal
    }
  } else {
    for i in 0..<allocation.length() {
      allocation[i] = total_hours * weights[i] / weight_total
    }
  }
  allocation
}

///|
/// Allocates monitoring hours with explicit lower and upper per-node caps.
pub fn allocate_monitoring_effort_with_caps(
  profiles : Array[NodeRiskProfile],
  total_hours : Double,
  minimum_hours~ : Double,
  maximum_hours~ : Double,
) -> Array[Double] {
  let count = profiles.length()
  let allocation = Array::make(count, 0.0)
  if count == 0 || total_hours <= 0.0 {
    return allocation
  }
  let lower = if minimum_hours < 0.0 { 0.0 } else { minimum_hours }
  let upper = if maximum_hours < lower { lower } else { maximum_hours }
  let minimum_total = lower * count.to_double()
  if total_hours <= minimum_total {
    let equal = total_hours / count.to_double()
    for i in 0..<count {
      allocation[i] = equal
    }
    return allocation
  }
  let base = allocate_monitoring_effort(profiles, total_hours)
  for i in 0..<count {
    let value = if base[i] < lower { lower } else { base[i] }
    allocation[i] = if value > upper { upper } else { value }
  }
  rebalance_capped_allocation(allocation, total_hours, lower, upper)
  allocation
}

///|
fn rebalance_capped_allocation(
  allocation : Array[Double],
  target : Double,
  lower : Double,
  upper : Double,
) -> Unit {
  let mut total = 0.0
  for value in allocation {
    total = total + value
  }
  let mut remaining = target - total
  if remaining > 0.000001 {
    for i in 0..<allocation.length() {
      if remaining <= 0.000001 {
        break
      }
      let room = upper - allocation[i]
      if room > 0.0 {
        let add = if room < remaining { room } else { remaining }
        allocation[i] = allocation[i] + add
        remaining = remaining - add
      }
    }
  } else if remaining < -0.000001 {
    remaining = -remaining
    for i in 0..<allocation.length() {
      if remaining <= 0.000001 {
        break
      }
      let room = allocation[i] - lower
      if room > 0.0 {
        let subtract = if room < remaining { room } else { remaining }
        allocation[i] = allocation[i] - subtract
        remaining = remaining - subtract
      }
    }
  }
}

///|
/// Selects the highest-risk nodes under a count budget.
pub fn select_intervention_indices(
  profiles : Array[NodeRiskProfile],
  budget : Int,
) -> Array[Int] {
  rank_intervention_indices(profiles, budget)
}

///|
/// Computes the risk coverage achieved by a selected node set.
pub fn intervention_risk_coverage(
  profiles : Array[NodeRiskProfile],
  selected_indices : Array[Int],
) -> Double {
  if profiles.length() == 0 {
    return 0.0
  }
  let mut total = 0.0
  let mut covered = 0.0
  for profile in profiles {
    total = total + profile.risk_score
    for selected in selected_indices {
      if selected == profile.node_index {
        covered = covered + profile.risk_score
        break
      }
    }
  }
  if total > 0.0 {
    covered / total
  } else {
    0.0
  }
}

///|
/// Computes a network observation delta without mutating either matrix.
pub fn compare_network_observations(
  baseline : @matrix.DispersalMatrix,
  observed : @matrix.DispersalMatrix,
) -> NetworkDelta {
  let baseline_flux = positive_flux(baseline)
  let observed_flux = positive_flux(observed)
  let retention = if baseline_flux > 0.0 {
    clamp_unit(observed_flux / baseline_flux)
  } else {
    0.0
  }
  let baseline_report = @matrix.validate_transition_matrix(baseline)
  let observed_report = @matrix.validate_transition_matrix(observed)
  {
    baseline_flux,
    observed_flux,
    retention_ratio: retention,
    density_delta: observed_report.density() - baseline_report.density(),
    quality_delta: observed_report.quality_score() -
    baseline_report.quality_score(),
  }
}

///|
/// Returns an intervention priority score from risk, influence, and isolation.
pub fn intervention_priority(profile : NodeRiskProfile) -> Double {
  clamp_unit(
    profile.risk_score * 0.5 + profile.influence * 0.3 + profile.isolation * 0.2,
  )
}

///|
/// Ranks profiles using the operational priority score.
pub fn rank_operational_priorities(
  profiles : Array[NodeRiskProfile],
  limit : Int,
) -> Array[Int] {
  let ranked = []
  for profile in profiles {
    ranked.push(profile.node_index)
  }
  for i in 1..<ranked.length() {
    let current = ranked[i]
    let current_score = priority_score(profiles, current)
    let mut j = i - 1
    while j >= 0 && priority_score(profiles, ranked[j]) < current_score {
      ranked[j + 1] = ranked[j]
      j = j - 1
    }
    ranked[j + 1] = current
  }
  let count = if limit <= 0 {
    0
  } else if limit > ranked.length() {
    ranked.length()
  } else {
    limit
  }
  let result = []
  for i in 0..<count {
    result.push(ranked[i])
  }
  result
}

///|
fn priority_score(
  profiles : Array[NodeRiskProfile],
  node_index : Int,
) -> Double {
  for profile in profiles {
    if profile.node_index == node_index {
      return intervention_priority(profile)
    }
  }
  0.0
}

///|
/// Returns the mean risk of a selected intervention set.
pub fn mean_selected_risk(
  profiles : Array[NodeRiskProfile],
  selected_indices : Array[Int],
) -> Double {
  if selected_indices.length() == 0 {
    return 0.0
  }
  let mut total = 0.0
  let mut found = 0
  for selected in selected_indices {
    for profile in profiles {
      if profile.node_index == selected {
        total = total + profile.risk_score
        found = found + 1
        break
      }
    }
  }
  if found > 0 {
    total / found.to_double()
  } else {
    0.0
  }
}

///|
/// Returns a compact risk summary: count, mean risk, and covered risk.
pub fn summarize_intervention_set(
  profiles : Array[NodeRiskProfile],
  selected_indices : Array[Int],
) -> Array[Double] {
  let mut total = 0.0
  for profile in profiles {
    total = total + profile.risk_score
  }
  [
    profiles.length().to_double(),
    if profiles.length() > 0 {
      total / profiles.length().to_double()
    } else {
      0.0
    },
    intervention_risk_coverage(profiles, selected_indices),
    mean_selected_risk(profiles, selected_indices),
  ]
}
