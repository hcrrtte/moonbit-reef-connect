///|
/// Target ecological and spatial constraints for Marine Protected Area planning
pub struct MPAConstraints {
  max_protected_area_km2 : Double
  target_num_mpas : Int
  min_network_coverage : Double
} derive(Debug, Eq)

///|
/// Creates MPA planning constraints
pub fn MPAConstraints::new(
  max_protected_area_km2? : Double = 100.0,
  target_num_mpas? : Int = 3,
  min_network_coverage? : Double = 0.3,
) -> MPAConstraints {
  { max_protected_area_km2, target_num_mpas, min_network_coverage }
}

///|
/// Candidate portfolio of designated Marine Protected Area reef patches
pub struct MPACandidateSet {
  selected_node_indices : Array[Int]
  total_area_km2 : Double
  network_retention_score : Double
  fitness_score : Double
} derive(Debug, Eq)

///|
/// Creates candidate set
pub fn MPACandidateSet::new(
  selected_node_indices~ : Array[Int],
  total_area_km2~ : Double,
  network_retention_score~ : Double,
  fitness_score~ : Double,
) -> MPACandidateSet {
  {
    selected_node_indices,
    total_area_km2,
    network_retention_score,
    fitness_score,
  }
}
