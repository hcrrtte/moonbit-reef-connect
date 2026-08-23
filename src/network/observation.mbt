///|
/// Observable structural and flow statistics for a reef connectivity graph.
pub struct NetworkObservationReport {
  node_count : Int
  edge_count : Int
  total_weight : Double
  density : Double
  average_out_weight : Double
  strongest_source : Int
  strongest_sink : Int
  reciprocity : Double
  isolated_nodes : Int
  mean_transition_entropy : Double
} derive(Debug, Eq)

///|
/// Change in network flow and structure between two matrix observations.
pub struct NetworkDelta {
  baseline_flux : Double
  observed_flux : Double
  retention_ratio : Double
  density_delta : Double
  quality_delta : Double
} derive(Debug, Eq)

///|
fn positive_flux(mat : @matrix.DispersalMatrix) -> Double {
  let mut total = 0.0
  for i in 0..<mat.num_reefs {
    for j in 0..<mat.num_reefs {
      let value = mat.get(i, j)
      if value > 0.0 {
        total = total + value
      }
    }
  }
  total
}

///|
fn row_weight(mat : @matrix.DispersalMatrix, row : Int) -> Double {
  let mut total = 0.0
  if row >= 0 && row < mat.num_reefs {
    for col in 0..<mat.num_reefs {
      let value = mat.get(row, col)
      if value > 0.0 {
        total = total + value
      }
    }
  }
  total
}

///|
fn column_weight(mat : @matrix.DispersalMatrix, col : Int) -> Double {
  let mut total = 0.0
  if col >= 0 && col < mat.num_reefs {
    for row in 0..<mat.num_reefs {
      let value = mat.get(row, col)
      if value > 0.0 {
        total = total + value
      }
    }
  }
  total
}

///|
fn edge_count(mat : @matrix.DispersalMatrix) -> Int {
  let mut count = 0
  for row in 0..<mat.num_reefs {
    for col in 0..<mat.num_reefs {
      if mat.get(row, col) > 0.0 {
        count = count + 1
      }
    }
  }
  count
}

///|
/// Creates an observation report from graph topology and transition weights.
pub fn summarize_network(
  graph : ReefGraph,
  mat : @matrix.DispersalMatrix,
) -> NetworkObservationReport {
  let n = graph.num_nodes
  let edges = edge_count(mat)
  let total = positive_flux(mat)
  let mut strongest_source = -1
  let mut strongest_source_weight = -1.0
  let mut strongest_sink = -1
  let mut strongest_sink_weight = -1.0
  let mut isolated = 0

  for i in 0..<n {
    let outgoing = row_weight(mat, i)
    let incoming = column_weight(mat, i)
    if outgoing > strongest_source_weight {
      strongest_source = i
      strongest_source_weight = outgoing
    }
    if incoming > strongest_sink_weight {
      strongest_sink = i
      strongest_sink_weight = incoming
    }
    if outgoing <= 0.0 && incoming <= 0.0 {
      isolated = isolated + 1
    }
  }

  let mut reciprocal_edges = 0
  for i in 0..<n {
    for j in 0..<n {
      if mat.get(i, j) > 0.0 && mat.get(j, i) > 0.0 {
        reciprocal_edges = reciprocal_edges + 1
      }
    }
  }
  let reciprocal_ratio = if edges > 0 {
    reciprocal_edges.to_double() / edges.to_double()
  } else {
    0.0
  }
  let cells = n * n
  {
    node_count: n,
    edge_count: edges,
    total_weight: total,
    density: if cells > 0 {
      edges.to_double() / cells.to_double()
    } else {
      0.0
    },
    average_out_weight: if n > 0 {
      total / n.to_double()
    } else {
      0.0
    },
    strongest_source,
    strongest_sink,
    reciprocity: reciprocal_ratio,
    isolated_nodes: isolated,
    mean_transition_entropy: @matrix.mean_transition_entropy(mat),
  }
}

///|
fn sort_indices_by_scores(scores : Array[Double]) -> Array[Int] {
  let indices = []
  for i in 0..<scores.length() {
    indices.push(i)
  }
  for i in 1..<indices.length() {
    let current = indices[i]
    let current_score = scores[current]
    let mut j = i - 1
    while j >= 0 && scores[indices[j]] < current_score {
      indices[j + 1] = indices[j]
      j = j - 1
    }
    indices[j + 1] = current
  }
  indices
}

///|
/// Ranks source nodes by total outgoing transition weight.
pub fn rank_source_indices(mat : @matrix.DispersalMatrix) -> Array[Int] {
  let scores = Array::make(mat.num_reefs, 0.0)
  for i in 0..<mat.num_reefs {
    scores[i] = row_weight(mat, i)
  }
  sort_indices_by_scores(scores)
}

///|
/// Ranks sink nodes by total incoming transition weight.
pub fn rank_sink_indices(mat : @matrix.DispersalMatrix) -> Array[Int] {
  let scores = Array::make(mat.num_reefs, 0.0)
  for i in 0..<mat.num_reefs {
    scores[i] = column_weight(mat, i)
  }
  sort_indices_by_scores(scores)
}

///|
/// Returns up to `limit` source indices, preserving score order.
pub fn top_sources(mat : @matrix.DispersalMatrix, limit : Int) -> Array[Int] {
  let ranked = rank_source_indices(mat)
  let count = if limit < 0 {
    0
  } else if limit > ranked.length() {
    ranked.length()
  } else {
    limit
  }
  let result = []
  for i in 0..<count {
    result.push(ranked[i])
  }
  result
}

///|
/// Returns up to `limit` sink indices, preserving score order.
pub fn top_sinks(mat : @matrix.DispersalMatrix, limit : Int) -> Array[Int] {
  let ranked = rank_sink_indices(mat)
  let count = if limit < 0 {
    0
  } else if limit > ranked.length() {
    ranked.length()
  } else {
    limit
  }
  let result = []
  for i in 0..<count {
    result.push(ranked[i])
  }
  result
}

///|
/// Returns each source's outgoing weight scaled by the strongest source.
pub fn normalized_source_scores(mat : @matrix.DispersalMatrix) -> Array[Double] {
  let scores = Array::make(mat.num_reefs, 0.0)
  let mut maximum = 0.0
  for i in 0..<mat.num_reefs {
    scores[i] = row_weight(mat, i)
    if scores[i] > maximum {
      maximum = scores[i]
    }
  }
  if maximum > 0.0 {
    for i in 0..<scores.length() {
      scores[i] = scores[i] / maximum
    }
  }
  scores
}

///|
/// Mean of all strictly positive directed edge weights.
pub fn mean_nonzero_edge_weight(mat : @matrix.DispersalMatrix) -> Double {
  let count = edge_count(mat)
  if count == 0 {
    return 0.0
  }
  positive_flux(mat) / count.to_double()
}

///|
/// Returns a linearly interpolated quantile of positive edge weights.
pub fn edge_weight_quantile(
  mat : @matrix.DispersalMatrix,
  probability : Double,
) -> Double {
  let values = []
  for i in 0..<mat.num_reefs {
    for j in 0..<mat.num_reefs {
      let value = mat.get(i, j)
      if value > 0.0 {
        values.push(value)
      }
    }
  }
  if values.length() == 0 {
    return 0.0
  }
  for i in 1..<values.length() {
    let key = values[i]
    let mut j = i - 1
    while j >= 0 && values[j] > key {
      values[j + 1] = values[j]
      j = j - 1
    }
    values[j + 1] = key
  }
  let p = if probability < 0.0 {
    0.0
  } else if probability > 1.0 {
    1.0
  } else {
    probability
  }
  let position = p * (values.length() - 1).to_double()
  let lower = position.to_int()
  let upper = if lower + 1 < values.length() { lower + 1 } else { lower }
  let fraction = position - lower.to_double()
  values[lower] * (1.0 - fraction) + values[upper] * fraction
}

///|
/// Computes outgoing minus incoming mass for a node.
pub fn source_sink_balance(mat : @matrix.DispersalMatrix, node : Int) -> Double {
  row_weight(mat, node) - column_weight(mat, node)
}

///|
/// Maximum absolute deviation of a matrix row sum from one.
pub fn network_conservation_error(mat : @matrix.DispersalMatrix) -> Double {
  let mut maximum = 0.0
  for row in 0..<mat.num_reefs {
    let error = @types.abs(row_weight(mat, row) - 1.0)
    if error > maximum {
      maximum = error
    }
  }
  maximum
}

///|
/// Compares total positive flow, density, and matrix quality between scenarios.
pub fn compare_networks(
  baseline : @matrix.DispersalMatrix,
  observed : @matrix.DispersalMatrix,
) -> NetworkDelta {
  let base_flux = positive_flux(baseline)
  let observed_flux = positive_flux(observed)
  let retention = if base_flux > 0.0 { observed_flux / base_flux } else { 0.0 }
  let base_diagnostics = @matrix.validate_transition_matrix(baseline)
  let observed_diagnostics = @matrix.validate_transition_matrix(observed)
  {
    baseline_flux: base_flux,
    observed_flux,
    retention_ratio: retention,
    density_delta: observed_diagnostics.density() - base_diagnostics.density(),
    quality_delta: observed_diagnostics.quality_score() -
    base_diagnostics.quality_score(),
  }
}
