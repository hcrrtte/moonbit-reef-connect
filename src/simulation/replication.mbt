///|
/// Summary of deterministic repeated simulation runs.
pub struct ReplicationSummary {
  results : Array[SimulationResult]
  seeds : Array[Int]
  settled_rate_interval : @types.ConfidenceInterval
  dead_rate_interval : @types.ConfidenceInterval
  lost_rate_interval : @types.ConfidenceInterval
} derive(Debug, Eq)

///|
/// Runs a simulator with a reproducible arithmetic seed sequence.
pub fn run_replicates(
  simulator : DispersalSimulator,
  replicates? : Int = 3,
  base_seed? : Int = 100,
) -> ReplicationSummary {
  let results = []
  let seeds = []
  let settled_rates = []
  let dead_rates = []
  let lost_rates = []
  let count = if replicates > 0 { replicates } else { 0 }
  for index in 0..<count {
    let seed = base_seed + index * 7919
    let result = simulator.run(seed~)
    let diagnostics = SimulationDiagnostics::from_result(result)
    results.push(result)
    seeds.push(seed)
    settled_rates.push(diagnostics.settled_rate())
    dead_rates.push(diagnostics.dead_rate())
    lost_rates.push(diagnostics.lost_rate())
  }
  {
    results,
    seeds,
    settled_rate_interval: @types.confidence_interval_95(settled_rates),
    dead_rate_interval: @types.confidence_interval_95(dead_rates),
    lost_rate_interval: @types.confidence_interval_95(lost_rates),
  }
}

///|
/// Returns the number of replicated runs.
pub fn ReplicationSummary::replication_count(self : ReplicationSummary) -> Int {
  self.results.length()
}

///|
/// Returns the explicit seed list.
pub fn ReplicationSummary::seeds(self : ReplicationSummary) -> Array[Int] {
  self.seeds
}

///|
/// Returns all individual results.
pub fn ReplicationSummary::results(
  self : ReplicationSummary,
) -> Array[SimulationResult] {
  self.results
}

///|
/// Returns the settled-rate interval.
pub fn ReplicationSummary::settled_rate_interval(
  self : ReplicationSummary,
) -> @types.ConfidenceInterval {
  self.settled_rate_interval
}

///|
/// Returns the dead-rate interval.
pub fn ReplicationSummary::dead_rate_interval(
  self : ReplicationSummary,
) -> @types.ConfidenceInterval {
  self.dead_rate_interval
}

///|
/// Returns the out-of-bounds-rate interval.
pub fn ReplicationSummary::lost_rate_interval(
  self : ReplicationSummary,
) -> @types.ConfidenceInterval {
  self.lost_rate_interval
}

///|
/// Checks every stored result for count conservation.
pub fn ReplicationSummary::all_counts_are_conserved(
  self : ReplicationSummary,
) -> Bool {
  for result in self.results {
    if !result.counts_are_conserved() {
      return false
    }
  }
  true
}
