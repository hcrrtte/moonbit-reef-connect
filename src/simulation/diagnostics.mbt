///|
/// Derived rates and conservation checks for one simulation run.
pub struct SimulationDiagnostics {
  total_particles : Int
  outcome_count : Int
  unresolved_count : Int
  settled_rate : Double
  dead_rate : Double
  lost_rate : Double
  source_settlement_rates : Array[Double]
} derive(Debug, Eq)

///|
/// Builds diagnostics without changing the simulation result.
pub fn SimulationDiagnostics::from_result(
  result : SimulationResult,
) -> SimulationDiagnostics {
  let outcome_count = result.settled_count +
    result.dead_count +
    result.lost_count
  let unresolved_count = if result.total_particles > outcome_count {
    result.total_particles - outcome_count
  } else {
    0
  }
  let denominator = if result.total_particles > 0 {
    result.total_particles.to_double()
  } else {
    1.0
  }
  let source_rates = Array::make(result.num_reefs, 0.0)
  if result.num_reefs > 0 {
    let per_source = result.total_particles.to_double() /
      result.num_reefs.to_double()
    let source_denominator = if per_source > 0.0 { per_source } else { 1.0 }
    for source in 0..<result.num_reefs {
      let mut settled = 0
      for destination in 0..<result.num_reefs {
        settled = settled + result.get_transition_count(source, destination)
      }
      source_rates[source] = settled.to_double() / source_denominator
    }
  }
  {
    total_particles: result.total_particles,
    outcome_count,
    unresolved_count,
    settled_rate: result.settled_count.to_double() / denominator,
    dead_rate: result.dead_count.to_double() / denominator,
    lost_rate: result.lost_count.to_double() / denominator,
    source_settlement_rates: source_rates,
  }
}

///|
/// Returns the number of particles released.
pub fn SimulationDiagnostics::total_particles(
  self : SimulationDiagnostics,
) -> Int {
  self.total_particles
}

///|
/// Returns the number of particles with a terminal outcome.
pub fn SimulationDiagnostics::outcome_count(
  self : SimulationDiagnostics,
) -> Int {
  self.outcome_count
}

///|
/// Returns the number of particles without a terminal outcome at simulation end.
pub fn SimulationDiagnostics::unresolved_count(
  self : SimulationDiagnostics,
) -> Int {
  self.unresolved_count
}

///|
/// Returns the settled fraction.
pub fn SimulationDiagnostics::settled_rate(
  self : SimulationDiagnostics,
) -> Double {
  self.settled_rate
}

///|
/// Returns the dead fraction.
pub fn SimulationDiagnostics::dead_rate(self : SimulationDiagnostics) -> Double {
  self.dead_rate
}

///|
/// Returns the out-of-bounds fraction.
pub fn SimulationDiagnostics::lost_rate(self : SimulationDiagnostics) -> Double {
  self.lost_rate
}

///|
/// Returns one settlement fraction per source reef.
pub fn SimulationDiagnostics::source_settlement_rates(
  self : SimulationDiagnostics,
) -> Array[Double] {
  self.source_settlement_rates
}

///|
/// Checks that terminal outcome counts never exceed released particles.
pub fn SimulationResult::counts_are_conserved(self : SimulationResult) -> Bool {
  self.settled_count + self.dead_count + self.lost_count <= self.total_particles
}
