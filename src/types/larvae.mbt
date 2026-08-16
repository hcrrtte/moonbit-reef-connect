///|
/// Biological life-history traits for pelagic coral larvae
pub struct LarvalTraits {
  species_name : String
  pld_min_days : Double
  pld_max_days : Double
  daily_mortality_rate : Double
  swim_speed_m_s : Double
  competency_peak_days : Double
} derive(Debug, Eq)

///|
/// Default construct larval traits for acropora corals
pub fn LarvalTraits::acropora_default() -> LarvalTraits {
  {
    species_name: "Acropora millepora",
    pld_min_days: 4.0,
    pld_max_days: 30.0,
    daily_mortality_rate: 0.15,
    swim_speed_m_s: 0.005,
    competency_peak_days: 10.0,
  }
}

///|
/// Default construct larval traits for broadcast spawning corals (e.g. Porites)
pub fn LarvalTraits::porites_default() -> LarvalTraits {
  {
    species_name: "Porites lutea",
    pld_min_days: 6.0,
    pld_max_days: 45.0,
    daily_mortality_rate: 0.10,
    swim_speed_m_s: 0.008,
    competency_peak_days: 14.0,
  }
}

///|
/// Computes cumulative survival rate after drifting for `age_days`
pub fn LarvalTraits::survival_rate(
  self : LarvalTraits,
  age_days : Double,
) -> Double {
  if age_days < 0.0 {
    1.0
  } else {
    let exponent = -self.daily_mortality_rate * age_days
    let res = exp(exponent)
    if res < 0.0 {
      0.0
    } else if res > 1.0 {
      1.0
    } else {
      res
    }
  }
}

///|
/// Computes larval competency probability for settlement at age_days
pub fn LarvalTraits::competency_probability(
  self : LarvalTraits,
  age_days : Double,
) -> Double {
  if age_days < self.pld_min_days || age_days > self.pld_max_days {
    0.0
  } else {
    let span = self.pld_max_days - self.pld_min_days
    if span <= 0.0 {
      1.0
    } else {
      let norm = (age_days - self.pld_min_days) / span
      4.0 * norm * (1.0 - norm)
    }
  }
}
