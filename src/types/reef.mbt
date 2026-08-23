///|
/// Substrate composition breakdown of a coral reef patch
pub struct SubstrateComposition {
  live_coral_cover_pct : Double
  crustose_coralline_algae_pct : Double
  macroalgae_turf_pct : Double
  sand_rubble_pct : Double
} derive(Debug, Eq)

///|
/// Creates substrate composition profile
pub fn SubstrateComposition::new(
  live_coral_cover_pct? : Double = 35.0,
  crustose_coralline_algae_pct? : Double = 25.0,
  macroalgae_turf_pct? : Double = 20.0,
  sand_rubble_pct? : Double = 20.0,
) -> SubstrateComposition {
  {
    live_coral_cover_pct,
    crustose_coralline_algae_pct,
    macroalgae_turf_pct,
    sand_rubble_pct,
  }
}

///|
/// Computes habitat suitability index for larval settlement (0.0 to 1.0)
pub fn SubstrateComposition::settlement_suitability(
  self : SubstrateComposition,
) -> Double {
  let score = (
      self.live_coral_cover_pct * 0.4 +
      self.crustose_coralline_algae_pct * 0.6 -
      self.macroalgae_turf_pct * 0.3
    ) /
    100.0
  if score < 0.05 {
    0.05
  } else if score > 1.0 {
    1.0
  } else {
    score
  }
}

///|
/// Marine Coral Reef Node representing a habitat patch
pub struct ReefNode {
  id : Int
  name : String
  location : Point2D
  area_km2 : Double
  carrying_capacity : Double
  habitat_quality : Double
  substrate_type : String
  larval_production : Double
  is_mpa : Bool
  buffer_radius_km : Double
  substrate : SubstrateComposition
  degree_heating_weeks : Double
} derive(Debug, Eq)

///|
/// Creates a new coral reef node
pub fn ReefNode::new(
  id~ : Int,
  name~ : String,
  location~ : Point2D,
  area_km2~ : Double,
  carrying_capacity? : Double = 1000000.0,
  habitat_quality? : Double = 1.0,
  substrate_type? : String = "HardCoral",
  larval_production? : Double = 500000.0,
  is_mpa? : Bool = false,
  buffer_radius_km? : Double = 2.0,
  substrate? : SubstrateComposition = SubstrateComposition::new(),
  degree_heating_weeks? : Double = 0.0,
) -> ReefNode {
  {
    id,
    name,
    location,
    area_km2,
    carrying_capacity,
    habitat_quality,
    substrate_type,
    larval_production,
    is_mpa,
    buffer_radius_km,
    substrate,
    degree_heating_weeks,
  }
}

///|
/// Calculates effective larval output considering heat stress (DHW) and substrate quality
pub fn ReefNode::effective_larval_output(self : ReefNode) -> Double {
  // Thermal bleaching penalty factor: exp(-0.2 * DHW)
  let thermal_penalty = exp(-0.2 * self.degree_heating_weeks)
  let quality = self.habitat_quality * self.substrate.settlement_suitability()
  self.larval_production * self.area_km2 * quality * thermal_penalty
}

///| Evaluates Beverton-Holt post-settlement recruitment bottleneck

///|
/// R = (alpha * S) / (1 + beta * S)
pub fn ReefNode::beverton_holt_recruitment(
  self : ReefNode,
  settled_larvae_count : Double,
  alpha? : Double = 0.1,
  beta? : Double = 0.00001,
) -> Double {
  if settled_larvae_count <= 0.0 {
    0.0
  } else {
    let recruits = alpha *
      settled_larvae_count /
      (1.0 + beta * settled_larvae_count)
    if recruits > self.carrying_capacity {
      self.carrying_capacity
    } else {
      recruits
    }
  }
}

///|
/// Evaluates Ricker overcompensation recruitment model: R = S * exp(r * (1 - S / K))
pub fn ReefNode::ricker_recruitment(
  self : ReefNode,
  settled_larvae_count : Double,
  r? : Double = 0.5,
) -> Double {
  if settled_larvae_count <= 0.0 {
    0.0
  } else {
    let s_ratio = settled_larvae_count / self.carrying_capacity
    let recruits = settled_larvae_count * exp(r * (1.0 - s_ratio))
    if recruits < 0.0 {
      0.0
    } else {
      recruits
    }
  }
}

///|
/// Checks if a 2D location falls within the reef's arrival buffer zone
pub fn ReefNode::contains_location(self : ReefNode, loc : Point2D) -> Bool {
  let dist = self.location.haversine_distance(loc)
  dist <= self.buffer_radius_km
}

///|
/// Distance between two reef nodes in km
pub fn ReefNode::distance_to(self : ReefNode, other : ReefNode) -> Double {
  self.location.haversine_distance(other.location)
}
