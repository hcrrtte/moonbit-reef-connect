///|
/// Larval developmental stages from release to settlement
pub enum DevelopmentalStage {
  Embryo
  EarlyPlanula
  LatePlanula
  CompetentPlanula
  SettledPolyp
} derive(Debug, Eq)

///|
/// Biological life-history traits for pelagic coral larvae
pub struct LarvalTraits {
  species_name : String
  pld_min_days : Double
  pld_max_days : Double
  daily_mortality_rate : Double
  swim_speed_m_s : Double
  competency_peak_days : Double
  vertical_migration_depth_m : Double
  thermal_optimum_celsius : Double
  thermal_tolerance_range : Double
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
    vertical_migration_depth_m: 5.0,
    thermal_optimum_celsius: 28.0,
    thermal_tolerance_range: 3.0,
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
    vertical_migration_depth_m: 10.0,
    thermal_optimum_celsius: 29.0,
    thermal_tolerance_range: 3.5,
  }
}

///|
/// Computes developmental stage based on larval age in days and settlement status
pub fn LarvalTraits::get_developmental_stage(
  self : LarvalTraits,
  age_days : Double,
  is_settled? : Bool = false,
) -> DevelopmentalStage {
  if is_settled {
    SettledPolyp
  } else if age_days < 1.0 {
    Embryo
  } else if age_days < self.pld_min_days {
    EarlyPlanula
  } else if age_days <= self.pld_max_days {
    CompetentPlanula
  } else {
    LatePlanula
  }
}

///|
/// Computes cumulative survival rate after drifting for `age_days` under ambient temperature
pub fn LarvalTraits::survival_rate(
  self : LarvalTraits,
  age_days : Double,
  ambient_temp_celsius? : Double = 28.0,
) -> Double {
  if age_days < 0.0 {
    1.0
  } else {
    let temp_diff = abs(ambient_temp_celsius - self.thermal_optimum_celsius)
    let thermal_stress = if temp_diff > self.thermal_tolerance_range {
      1.0 + (temp_diff - self.thermal_tolerance_range) * 0.5
    } else {
      1.0
    }

    let effective_mortality = self.daily_mortality_rate * thermal_stress
    let exponent = -effective_mortality * age_days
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

///|
/// Target diel vertical migration (DVM) depth at hour_of_day (0 to 24)
pub fn LarvalTraits::target_dvm_depth(
  self : LarvalTraits,
  hour_of_day : Double,
) -> Double {
  let pi = 3.14159265358979323846
  let cycle = cos(hour_of_day / 24.0 * 2.0 * pi)
  let depth = self.vertical_migration_depth_m * (1.0 + cycle) / 2.0
  if depth < 0.5 {
    0.5
  } else {
    depth
  }
}
