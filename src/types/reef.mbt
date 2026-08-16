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
  }
}

///|
/// Calculates effective larval output based on area, quality, and baseline production
pub fn ReefNode::effective_larval_output(self : ReefNode) -> Double {
  self.larval_production * self.area_km2 * self.habitat_quality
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
