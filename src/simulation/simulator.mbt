///|
/// Configuration parameters for larval dispersal simulation
pub struct SimulationConfig {
  total_duration_days : Double
  dt_hours : Double
  particles_per_reef : Int
} derive(Debug, Eq)

///|
/// Creates a new simulation config
pub fn SimulationConfig::new(
  total_duration_days? : Double = 30.0,
  dt_hours? : Double = 1.0,
  particles_per_reef? : Int = 500,
) -> SimulationConfig {
  { total_duration_days, dt_hours, particles_per_reef }
}

///|
/// Default simulation config
pub fn SimulationConfig::default() -> SimulationConfig {
  SimulationConfig::new()
}

///|
/// Summary report of larval dispersal simulation run
pub struct SimulationResult {
  total_particles : Int
  settled_count : Int
  dead_count : Int
  lost_count : Int
  num_reefs : Int
  settled_counts : Array[Int]
} derive(Debug, Eq)

///|
/// Creates simulation result
pub fn SimulationResult::new(
  total_particles~ : Int,
  settled_count~ : Int,
  dead_count~ : Int,
  lost_count~ : Int,
  num_reefs~ : Int,
  settled_counts~ : Array[Int],
) -> SimulationResult {
  {
    total_particles,
    settled_count,
    dead_count,
    lost_count,
    num_reefs,
    settled_counts,
  }
}

///|
/// Returns count of particles that drifted from source_id to dest_id
pub fn SimulationResult::get_transition_count(
  self : SimulationResult,
  source_idx : Int,
  dest_idx : Int,
) -> Int {
  if source_idx >= 0 &&
    source_idx < self.num_reefs &&
    dest_idx >= 0 &&
    dest_idx < self.num_reefs {
    self.settled_counts[source_idx * self.num_reefs + dest_idx]
  } else {
    0
  }
}

///|
/// Dispersal simulator for executing Monte Carlo particle trajectories
pub struct DispersalSimulator {
  flow : @types.FlowField
  reefs : Array[@types.ReefNode]
  config : SimulationConfig
  traits : @types.LarvalTraits
} derive(Debug, Eq)

///|
/// Creates a new dispersal simulator
pub fn DispersalSimulator::new(
  flow~ : @types.FlowField,
  reefs~ : Array[@types.ReefNode],
  config? : SimulationConfig = SimulationConfig::default(),
  traits? : @types.LarvalTraits = @types.LarvalTraits::acropora_default(),
) -> DispersalSimulator {
  { flow, reefs, config, traits }
}

///|
/// Runs full Monte Carlo simulation across all reef release sites
pub fn DispersalSimulator::run(
  self : DispersalSimulator,
  seed? : Int = 42,
) -> SimulationResult {
  let num_reefs = self.reefs.length()
  let settled_counts = Array::make(num_reefs * num_reefs, 0)
  let particles_per_reef = if self.config.particles_per_reef > 0 {
    self.config.particles_per_reef
  } else {
    0
  }
  let total_particles = num_reefs * particles_per_reef
  if !@types.validate_reefs(self.reefs).is_valid() {
    return SimulationResult::new(
      total_particles~,
      settled_count=0,
      dead_count=0,
      lost_count=total_particles,
      num_reefs~,
      settled_counts~,
    )
  }

  let rng = RandomGen::new(seed)
  let engine = SettlementEngine::new(self.reefs)

  let mut total_settled = 0
  let mut total_dead = 0
  let mut total_lost = 0

  let max_steps = (self.config.total_duration_days * 24.0 / self.config.dt_hours).to_int()

  for src_idx, source_reef in self.reefs {
    for p_idx in 0..<particles_per_reef {
      let particle_id = src_idx * particles_per_reef + p_idx
      let p = Particle::new(
        id=particle_id,
        source_reef_id=source_reef.id,
        location=source_reef.location,
        traits=self.traits,
      )

      for _ in 0..<max_steps {
        p.step_rk4(self.flow, self.config.dt_hours, rng)
        engine.evaluate(p, rng)

        match p.state {
          Settled(dest_reef_id) => {
            total_settled = total_settled + 1
            for d_idx, d_reef in self.reefs {
              if d_reef.id == dest_reef_id {
                let cell_idx = src_idx * num_reefs + d_idx
                settled_counts[cell_idx] = settled_counts[cell_idx] + 1
                break
              }
            }
            break
          }
          Dead => {
            total_dead = total_dead + 1
            break
          }
          OutOfBounds => {
            total_lost = total_lost + 1
            break
          }
          _ => ()
        }
      }
    }
  }

  {
    total_particles,
    settled_count: total_settled,
    dead_count: total_dead,
    lost_count: total_lost,
    num_reefs,
    settled_counts,
  }
}
