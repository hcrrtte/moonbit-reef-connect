///|
/// Retention curve under an ordered sequence of reef failures.
pub struct RobustnessCurve {
  removed_nodes : Array[Int]
  retention_ratios : Array[Double]
  baseline_flux : Double
} derive(Debug, Eq)

///|
/// Number of observations, including the intact baseline.
pub fn RobustnessCurve::steps(self : RobustnessCurve) -> Int {
  self.retention_ratios.length()
}

///|
/// Trapezoidal area under the normalized retention curve.
pub fn RobustnessCurve::area_under_curve(self : RobustnessCurve) -> Double {
  if self.retention_ratios.length() < 2 {
    return 0.0
  }
  let mut area = 0.0
  for i in 0..<(self.retention_ratios.length() - 1) {
    area = area +
      (self.retention_ratios[i] + self.retention_ratios[i + 1]) / 2.0
  }
  area
}

///|
/// Returns the retention ratio at an observation index, or zero if invalid.
pub fn RobustnessCurve::retention_at(
  self : RobustnessCurve,
  index : Int,
) -> Double {
  if index >= 0 && index < self.retention_ratios.length() {
    self.retention_ratios[index]
  } else {
    0.0
  }
}

///|
fn network_flux_for_active_nodes(
  mat : @matrix.DispersalMatrix,
  active : Array[Bool],
) -> Double {
  let mut flux = 0.0
  let n = active.length()
  for i in 0..<n {
    if active[i] {
      for j in 0..<n {
        if active[j] {
          let value = mat.get(i, j)
          if value > 0.0 {
            flux = flux + value
          }
        }
      }
    }
  }
  flux
}

///|
/// Measures connectivity retention after each failure in the supplied order.
///
/// The curve always starts with the intact network. Invalid or repeated node
/// indices are harmless and therefore useful for testing real-world event logs.
pub fn simulate_ordered_failures(
  reefs : Array[@types.ReefNode],
  mat : @matrix.DispersalMatrix,
  failure_order : Array[Int],
) -> RobustnessCurve {
  let n = reefs.length()
  let active = Array::make(n, true)
  let baseline = network_flux_for_active_nodes(mat, active)
  let ratios = []
  let baseline_ratio = if baseline > 0.0 { 1.0 } else { 0.0 }
  ratios.push(baseline_ratio)

  for failed_idx in failure_order {
    if failed_idx >= 0 && failed_idx < n {
      active[failed_idx] = false
    }
    let disturbed = network_flux_for_active_nodes(mat, active)
    let ratio = if baseline > 0.0 { disturbed / baseline } else { 0.0 }
    ratios.push(ratio)
  }
  {
    removed_nodes: failure_order,
    retention_ratios: ratios,
    baseline_flux: baseline,
  }
}
