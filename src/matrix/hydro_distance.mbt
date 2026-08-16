///|
/// Hydrodynamic oceanic distance and asymmetric dispersal resistance matrix
pub struct HydroDistanceMatrix {
  num_reefs : Int
  distances_km : Array[Double]
  asymmetric_resistance : Array[Double]
} derive(Debug, Eq)

///|
/// Creates empty hydro-distance matrix
pub fn HydroDistanceMatrix::new(num_reefs : Int) -> HydroDistanceMatrix {
  let count = num_reefs * num_reefs
  {
    num_reefs,
    distances_km: Array::make(count, 0.0),
    asymmetric_resistance: Array::make(count, 0.0),
  }
}

///|
/// Gets geographic distance in km between reef i and reef j
pub fn HydroDistanceMatrix::get_distance(
  self : HydroDistanceMatrix,
  i : Int,
  j : Int,
) -> Double {
  if i >= 0 && i < self.num_reefs && j >= 0 && j < self.num_reefs {
    self.distances_km[i * self.num_reefs + j]
  } else {
    0.0
  }
}

///|
/// Gets effective dispersal resistance from reef i to reef j
pub fn HydroDistanceMatrix::get_resistance(
  self : HydroDistanceMatrix,
  i : Int,
  j : Int,
) -> Double {
  if i >= 0 && i < self.num_reefs && j >= 0 && j < self.num_reefs {
    self.asymmetric_resistance[i * self.num_reefs + j]
  } else {
    0.0
  }
}

///|
/// Computes hydro-distance and directional resistance matrix for a set of reefs
pub fn HydroDistanceMatrix::compute(
  reefs : Array[@types.ReefNode],
  flow : @types.FlowField,
) -> HydroDistanceMatrix {
  let n = reefs.length()
  let mat = HydroDistanceMatrix::new(n)

  for i in 0..<n {
    for j in 0..<n {
      let r1 = reefs[i]
      let r2 = reefs[j]
      let dist = r1.distance_to(r2)
      mat.distances_km[i * n + j] = dist

      if i == j {
        mat.asymmetric_resistance[i * n + j] = 0.0
      } else {
        let mid_point = @types.Point2D::new(
          (r1.location.x + r2.location.x) / 2.0,
          (r1.location.y + r2.location.y) / 2.0,
        )
        let current_vel = flow.sample_velocity(mid_point)

        // Displacement vector component along current
        let dx = r2.location.x - r1.location.x
        let dy = r2.location.y - r1.location.y
        let len = @types.sqrt(dx * dx + dy * dy)

        let dot_product = if len > 0.0 {
          (dx * current_vel.u + dy * current_vel.v) / len
        } else {
          0.0
        }

        // Resistance penalty: tailored by current assisting or opposing direction
        let resistance_factor = if dot_product > 0.0 {
          1.0 / (1.0 + dot_product)
        } else {
          1.0 + @types.abs(dot_product) * 2.0
        }

        mat.asymmetric_resistance[i * n + j] = dist * resistance_factor
      }
    }
  }

  mat
}
