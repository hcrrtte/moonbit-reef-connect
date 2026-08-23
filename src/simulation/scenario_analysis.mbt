///|
/// A named, reproducible simulation control used for parameter sweeps.
///
/// Scenarios deliberately keep the model inputs explicit. This makes a
/// comparison auditable: each result can be regenerated from its label,
/// numerical controls, and seed without relying on process-global state.
pub struct SimulationScenario {
  label : String
  duration_days : Double
  dt_hours : Double
  particles_per_reef : Int
  seed : Int
} derive(Debug, Eq)

///|
/// Creates a simulation scenario and normalizes unsafe runtime controls.
pub fn SimulationScenario::new(
  label~ : String,
  duration_days~ : Double,
  dt_hours~ : Double,
  particles_per_reef~ : Int,
  seed~ : Int,
) -> SimulationScenario {
  let safe_label = if label.length() == 0 { "unnamed" } else { label }
  let safe_duration = if duration_days < 0.0 { 14.0 } else { duration_days }
  let safe_dt = if dt_hours <= 0.0 { 1.0 } else { dt_hours }
  let safe_particles = if particles_per_reef <= 0 {
    1
  } else {
    particles_per_reef
  }
  {
    label: safe_label,
    duration_days: safe_duration,
    dt_hours: safe_dt,
    particles_per_reef: safe_particles,
    seed,
  }
}

///|
/// Returns the display label used in reports.
pub fn SimulationScenario::label(self : SimulationScenario) -> String {
  self.label
}

///|
/// Returns the simulated duration in days.
pub fn SimulationScenario::duration_days(self : SimulationScenario) -> Double {
  self.duration_days
}

///|
/// Returns the integration step in hours.
pub fn SimulationScenario::dt_hours(self : SimulationScenario) -> Double {
  self.dt_hours
}

///|
/// Returns particles released from each source reef.
pub fn SimulationScenario::particles_per_reef(self : SimulationScenario) -> Int {
  self.particles_per_reef
}

///|
/// Returns the explicit pseudo-random seed.
pub fn SimulationScenario::seed(self : SimulationScenario) -> Int {
  self.seed
}

///|
/// Returns whether all controls satisfy the scenario contract.
pub fn SimulationScenario::is_valid(self : SimulationScenario) -> Bool {
  self.label.length() > 0 &&
  self.duration_days >= 0.0 &&
  self.dt_hours > 0.0 &&
  self.particles_per_reef > 0
}

///|
/// Copies a scenario with a different seed while retaining all other inputs.
pub fn SimulationScenario::with_seed(
  self : SimulationScenario,
  seed : Int,
) -> SimulationScenario {
  SimulationScenario::new(
    label=self.label,
    duration_days=self.duration_days,
    dt_hours=self.dt_hours,
    particles_per_reef=self.particles_per_reef,
    seed~,
  )
}

///|
/// Copies a scenario with a different duration.
pub fn SimulationScenario::with_duration(
  self : SimulationScenario,
  duration_days : Double,
) -> SimulationScenario {
  SimulationScenario::new(
    label=self.label,
    duration_days~,
    dt_hours=self.dt_hours,
    particles_per_reef=self.particles_per_reef,
    seed=self.seed,
  )
}

///|
/// Copies a scenario with a different release count.
pub fn SimulationScenario::with_particles(
  self : SimulationScenario,
  particles_per_reef : Int,
) -> SimulationScenario {
  SimulationScenario::new(
    label=self.label,
    duration_days=self.duration_days,
    dt_hours=self.dt_hours,
    particles_per_reef~,
    seed=self.seed,
  )
}

///|
/// A terminal-outcome summary for one named scenario.
pub struct ScenarioOutcome {
  label : String
  total_particles : Int
  settled_rate : Double
  dead_rate : Double
  lost_rate : Double
  unresolved_rate : Double
  source_settlement_rates : Array[Double]
} derive(Debug, Eq)

///|
/// Creates an outcome from rates, useful for downstream aggregation and tests.
pub fn ScenarioOutcome::from_rates(
  label~ : String,
  total_particles~ : Int,
  settled_rate~ : Double,
  dead_rate~ : Double,
  lost_rate~ : Double,
  unresolved_rate~ : Double,
  source_rates~ : Array[Double],
) -> ScenarioOutcome {
  {
    label,
    total_particles: if total_particles < 0 {
      0
    } else {
      total_particles
    },
    settled_rate: clamp_unit(settled_rate),
    dead_rate: clamp_unit(dead_rate),
    lost_rate: clamp_unit(lost_rate),
    unresolved_rate: clamp_unit(unresolved_rate),
    source_settlement_rates: source_rates,
  }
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
/// Returns the scenario label.
pub fn ScenarioOutcome::label(self : ScenarioOutcome) -> String {
  self.label
}

///|
/// Returns the number of released particles.
pub fn ScenarioOutcome::total_particles(self : ScenarioOutcome) -> Int {
  self.total_particles
}

///|
/// Returns the settled fraction.
pub fn ScenarioOutcome::settled_rate(self : ScenarioOutcome) -> Double {
  self.settled_rate
}

///|
/// Returns the dead fraction.
pub fn ScenarioOutcome::dead_rate(self : ScenarioOutcome) -> Double {
  self.dead_rate
}

///|
/// Returns the out-of-bounds fraction.
pub fn ScenarioOutcome::lost_rate(self : ScenarioOutcome) -> Double {
  self.lost_rate
}

///|
/// Returns the unresolved fraction at simulation end.
pub fn ScenarioOutcome::unresolved_rate(self : ScenarioOutcome) -> Double {
  self.unresolved_rate
}

///|
/// Returns a copy of the per-source settlement rates.
pub fn ScenarioOutcome::source_settlement_rates(
  self : ScenarioOutcome,
) -> Array[Double] {
  self.source_settlement_rates
}

///|
/// Checks that the four outcome rates form a valid probability budget.
pub fn ScenarioOutcome::is_conserved(self : ScenarioOutcome) -> Bool {
  let total = self.settled_rate +
    self.dead_rate +
    self.lost_rate +
    self.unresolved_rate
  total <= 1.000001 && total >= -0.000001
}

///|
/// Returns the mean settlement rate across source reefs.
pub fn ScenarioOutcome::mean_source_settlement_rate(
  self : ScenarioOutcome,
) -> Double {
  @types.mean(self.source_settlement_rates)
}

///|
/// Summary statistics for a collection of scenario outcomes.
pub struct ScenarioStatistics {
  count : Int
  mean_settled_rate : Double
  minimum_settled_rate : Double
  maximum_settled_rate : Double
  standard_deviation : Double
  interval : @types.ConfidenceInterval
} derive(Debug, Eq)

///|
/// Returns the number of outcomes in the summary.
pub fn ScenarioStatistics::count(self : ScenarioStatistics) -> Int {
  self.count
}

///|
/// Returns the mean settlement rate.
pub fn ScenarioStatistics::mean_settled_rate(
  self : ScenarioStatistics,
) -> Double {
  self.mean_settled_rate
}

///|
/// Returns the minimum settlement rate, or zero for an empty collection.
pub fn ScenarioStatistics::minimum_settled_rate(
  self : ScenarioStatistics,
) -> Double {
  self.minimum_settled_rate
}

///|
/// Returns the maximum settlement rate, or zero for an empty collection.
pub fn ScenarioStatistics::maximum_settled_rate(
  self : ScenarioStatistics,
) -> Double {
  self.maximum_settled_rate
}

///|
/// Returns the sample standard deviation.
pub fn ScenarioStatistics::standard_deviation(
  self : ScenarioStatistics,
) -> Double {
  self.standard_deviation
}

///|
/// Returns the normal-approximation confidence interval.
pub fn ScenarioStatistics::confidence_interval(
  self : ScenarioStatistics,
) -> @types.ConfidenceInterval {
  self.interval
}

///|
/// Comparison summary for a finite set of scenarios.
pub struct ScenarioComparison {
  outcomes : Array[ScenarioOutcome]
  ranking : Array[Int]
  best_index : Int
  worst_index : Int
  mean_settled_rate : Double
  settled_rate_spread : Double
} derive(Debug, Eq)

///|
/// Returns outcomes in their input order.
pub fn ScenarioComparison::outcomes(
  self : ScenarioComparison,
) -> Array[ScenarioOutcome] {
  self.outcomes
}

///|
/// Returns indices ordered by descending settlement rate.
pub fn ScenarioComparison::ranking(self : ScenarioComparison) -> Array[Int] {
  self.ranking
}

///|
/// Returns the best outcome index, or -1 for an empty comparison.
pub fn ScenarioComparison::best_index(self : ScenarioComparison) -> Int {
  self.best_index
}

///|
/// Returns the worst outcome index, or -1 for an empty comparison.
pub fn ScenarioComparison::worst_index(self : ScenarioComparison) -> Int {
  self.worst_index
}

///|
/// Returns the mean settlement rate.
pub fn ScenarioComparison::mean_settled_rate(
  self : ScenarioComparison,
) -> Double {
  self.mean_settled_rate
}

///|
/// Returns max settlement rate minus min settlement rate.
pub fn ScenarioComparison::settled_rate_spread(
  self : ScenarioComparison,
) -> Double {
  self.settled_rate_spread
}

///|
/// Constructs a normalized scenario from parallel control arrays.
pub fn scenario_grid(
  labels : Array[String],
  durations : Array[Double],
  particles_per_reef : Array[Int],
  seeds : Array[Int],
) -> Array[SimulationScenario] {
  let result = []
  for i in 0..<labels.length() {
    result.push(
      SimulationScenario::new(
        label=labels[i],
        duration_days=array_double_at(durations, i, 14.0),
        dt_hours=1.0,
        particles_per_reef=array_int_at(particles_per_reef, i, 100),
        seed=array_int_at(seeds, i, 100 + i * 7919),
      ),
    )
  }
  result
}

///|
fn array_double_at(
  values : Array[Double],
  index : Int,
  fallback : Double,
) -> Double {
  if index >= 0 && index < values.length() {
    values[index]
  } else {
    fallback
  }
}

///|
fn array_int_at(values : Array[Int], index : Int, fallback : Int) -> Int {
  if index >= 0 && index < values.length() {
    values[index]
  } else {
    fallback
  }
}

///|
/// Runs one explicit scenario against a reef set and flow field.
pub fn run_scenario(
  scenario : SimulationScenario,
  flow : @types.FlowField,
  reefs : Array[@types.ReefNode],
) -> ScenarioOutcome {
  let config = SimulationConfig::new(
    total_duration_days=scenario.duration_days,
    dt_hours=scenario.dt_hours,
    particles_per_reef=scenario.particles_per_reef,
  )
  let simulator = DispersalSimulator::new(flow~, reefs~, config~)
  let result = simulator.run(seed=scenario.seed)
  let diagnostics = SimulationDiagnostics::from_result(result)
  let unresolved_rate = if diagnostics.total_particles() > 0 {
    diagnostics.unresolved_count().to_double() /
    diagnostics.total_particles().to_double()
  } else {
    0.0
  }
  ScenarioOutcome::from_rates(
    label=scenario.label,
    total_particles=diagnostics.total_particles(),
    settled_rate=diagnostics.settled_rate(),
    dead_rate=diagnostics.dead_rate(),
    lost_rate=diagnostics.lost_rate(),
    unresolved_rate~,
    source_rates=diagnostics.source_settlement_rates(),
  )
}

///|
/// Runs every scenario in input order.
pub fn run_scenario_grid(
  scenarios : Array[SimulationScenario],
  flow : @types.FlowField,
  reefs : Array[@types.ReefNode],
) -> Array[ScenarioOutcome] {
  let outcomes = []
  for scenario in scenarios {
    outcomes.push(run_scenario(scenario, flow, reefs))
  }
  outcomes
}

///|
/// Runs a replicated scenario and returns one outcome per explicit seed.
pub fn run_scenario_replicates(
  scenario : SimulationScenario,
  flow : @types.FlowField,
  reefs : Array[@types.ReefNode],
  replicates : Int,
) -> Array[ScenarioOutcome] {
  let outcomes = []
  let count = if replicates > 0 { replicates } else { 0 }
  for i in 0..<count {
    let replicate = scenario.with_seed(scenario.seed + i * 7919)
    outcomes.push(run_scenario(replicate, flow, reefs))
  }
  outcomes
}

///|
/// Computes descriptive statistics for scenario settlement rates.
pub fn summarize_scenarios(
  outcomes : Array[ScenarioOutcome],
) -> ScenarioStatistics {
  let rates = []
  for outcome in outcomes {
    rates.push(outcome.settled_rate)
  }
  if rates.length() == 0 {
    return {
      count: 0,
      mean_settled_rate: 0.0,
      minimum_settled_rate: 0.0,
      maximum_settled_rate: 0.0,
      standard_deviation: 0.0,
      interval: @types.confidence_interval_95([]),
    }
  }
  let mut minimum = rates[0]
  let mut maximum = rates[0]
  for rate in rates {
    if rate < minimum {
      minimum = rate
    }
    if rate > maximum {
      maximum = rate
    }
  }
  {
    count: rates.length(),
    mean_settled_rate: @types.mean(rates),
    minimum_settled_rate: minimum,
    maximum_settled_rate: maximum,
    standard_deviation: @types.standard_deviation(rates),
    interval: @types.confidence_interval_95(rates),
  }
}

///|
/// Compares outcomes using a stable descending settlement-rate ranking.
pub fn compare_scenarios(
  outcomes : Array[ScenarioOutcome],
) -> ScenarioComparison {
  let ranking = []
  for i in 0..<outcomes.length() {
    ranking.push(i)
  }
  for i in 1..<ranking.length() {
    let current = ranking[i]
    let mut j = i - 1
    while j >= 0 &&
          outcomes[ranking[j]].settled_rate < outcomes[current].settled_rate {
      ranking[j + 1] = ranking[j]
      j = j - 1
    }
    ranking[j + 1] = current
  }
  let stats = summarize_scenarios(outcomes)
  let best = if ranking.length() > 0 { ranking[0] } else { -1 }
  let worst = if ranking.length() > 0 {
    ranking[ranking.length() - 1]
  } else {
    -1
  }
  {
    outcomes,
    ranking,
    best_index: best,
    worst_index: worst,
    mean_settled_rate: stats.mean_settled_rate,
    settled_rate_spread: stats.maximum_settled_rate - stats.minimum_settled_rate,
  }
}

///|
/// Returns whether a named outcome improves on a baseline by the requested margin.
pub fn outcome_improves_on(
  baseline : ScenarioOutcome,
  candidate : ScenarioOutcome,
  minimum_gain? : Double = 0.0,
) -> Bool {
  candidate.settled_rate - baseline.settled_rate >= minimum_gain
}

///|
/// Returns the weighted operational score used for a simple scenario dashboard.
pub fn scenario_operational_score(outcome : ScenarioOutcome) -> Double {
  let score = outcome.settled_rate * 0.65 +
    (1.0 - outcome.dead_rate) * 0.2 +
    (1.0 - outcome.lost_rate) * 0.1 +
    (1.0 - outcome.unresolved_rate) * 0.05
  clamp_unit(score)
}

///|
/// Returns all scenario scores in input order.
pub fn scenario_operational_scores(
  outcomes : Array[ScenarioOutcome],
) -> Array[Double] {
  let scores = []
  for outcome in outcomes {
    scores.push(scenario_operational_score(outcome))
  }
  scores
}
