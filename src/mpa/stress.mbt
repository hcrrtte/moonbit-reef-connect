///|
/// Summary report of connectivity robustness under climate stress or disturbance events
pub struct NetworkStressReport {
  baseline_connectivity : Double
  disturbed_connectivity : Double
  retention_ratio : Double
  critical_vulnerable_nodes : Array[Int]
} derive(Debug, Eq)

///|
/// Creates stress test report
pub fn NetworkStressReport::new(
  baseline_connectivity~ : Double,
  disturbed_connectivity~ : Double,
  retention_ratio~ : Double,
  critical_vulnerable_nodes~ : Array[Int],
) -> NetworkStressReport {
  {
    baseline_connectivity,
    disturbed_connectivity,
    retention_ratio,
    critical_vulnerable_nodes,
  }
}

///|
/// Metapopulation disturbance and network robustness stress tester
pub struct NetworkStressTester {
  reefs : Array[@types.ReefNode]
  mat : @matrix.DispersalMatrix
} derive(Debug, Eq)

///|
/// Creates stress tester
pub fn NetworkStressTester::new(
  reefs~ : Array[@types.ReefNode],
  mat~ : @matrix.DispersalMatrix,
) -> NetworkStressTester {
  { reefs, mat }
}

///|
/// Computes total network connectivity flux
pub fn NetworkStressTester::total_network_flux(
  mat : @matrix.DispersalMatrix,
) -> Double {
  let n = mat.num_reefs
  let mut total = 0.0
  for i in 0..<n {
    for j in 0..<n {
      total = total + mat.get(i, j)
    }
  }
  total
}

///|
/// Simulates coral bleaching / habitat destruction of specific reef patches
pub fn NetworkStressTester::simulate_patch_loss(
  self : NetworkStressTester,
  failed_node_indices : Array[Int],
) -> NetworkStressReport {
  let n = self.reefs.length()
  let is_failed = Array::make(n, false)
  for idx in failed_node_indices {
    if idx >= 0 && idx < n {
      is_failed[idx] = true
    }
  }

  let baseline = NetworkStressTester::total_network_flux(self.mat)
  let disturbed_mat = @matrix.DispersalMatrix::new(n)

  for i in 0..<n {
    for j in 0..<n {
      if !is_failed[i] && !is_failed[j] {
        disturbed_mat.set(i, j, self.mat.get(i, j))
      }
    }
  }

  let disturbed = NetworkStressTester::total_network_flux(disturbed_mat)
  let ratio = if baseline > 0.0 { disturbed / baseline } else { 0.0 }

  let vulnerable = []
  for i in 0..<n {
    if !is_failed[i] {
      let trial_mat = @matrix.DispersalMatrix::new(n)
      for r in 0..<n {
        for c in 0..<n {
          if !is_failed[r] && !is_failed[c] && r != i && c != i {
            trial_mat.set(r, c, self.mat.get(r, c))
          }
        }
      }
      let trial_flux = NetworkStressTester::total_network_flux(trial_mat)
      if baseline - trial_flux > baseline * 0.1 {
        vulnerable.push(i)
      }
    }
  }

  NetworkStressReport::new(
    baseline_connectivity=baseline,
    disturbed_connectivity=disturbed,
    retention_ratio=ratio,
    critical_vulnerable_nodes=vulnerable,
  )
}
