///|
/// Settlement & mortality evaluation engine for larval particles
pub struct SettlementEngine {
  reefs : Array[@types.ReefNode]
} derive(Debug, Eq)

///|
/// Creates a new settlement engine initialized with target reef patches
pub fn SettlementEngine::new(
  reefs : Array[@types.ReefNode],
) -> SettlementEngine {
  { reefs, }
}

///|
/// Evaluates settlement arrival and natural mortality for a particle step
pub fn SettlementEngine::evaluate(
  self : SettlementEngine,
  particle : Particle,
  rng : RandomGen,
) -> Unit {
  match particle.state {
    Dead | Settled(_) | OutOfBounds => return
    _ => ()
  }

  let age_days = particle.age_hours / 24.0

  let prev_age_days = (particle.age_hours - 1.0) / 24.0
  let prev_surv = particle.traits.survival_rate(prev_age_days)
  let curr_surv = particle.traits.survival_rate(age_days)
  let step_survival = if prev_surv <= 0.0 { 0.0 } else { curr_surv / prev_surv }

  if rng.next_double() > step_survival {
    particle.state = Dead
    return
  }

  if age_days > particle.traits.pld_max_days {
    particle.state = Dead
    return
  }

  let comp_prob = particle.traits.competency_probability(age_days)
  if comp_prob <= 0.0 {
    particle.state = Drifting
    return
  } else {
    particle.state = Competent
  }

  for reef in self.reefs {
    if reef.contains_location(particle.location) {
      let settlement_chance = comp_prob * reef.habitat_quality
      if rng.next_double() <= settlement_chance {
        particle.state = Settled(reef.id)
        return
      }
    }
  }
}
