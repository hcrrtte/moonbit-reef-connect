///|
/// Ecological connectivity metrics for an individual reef patch node
pub struct NodeMetrics {
  node_idx : Int
  in_degree : Double
  out_degree : Double
  weighted_in_degree : Double
  weighted_out_degree : Double
  source_sink_ratio : Double
  self_retention : Double
  closeness_centrality : Double
  betweenness_centrality : Double
  stepping_stone_index : Double
  pagerank_centrality : Double
} derive(Debug, Eq)

///|
/// Computes Source-Sink Ratio: S_i = (Out - In) / (Out + In), ranges from -1.0 (pure sink) to +1.0 (pure source)
pub fn compute_source_sink_ratio(out_deg : Double, in_deg : Double) -> Double {
  let denom = out_deg + in_deg
  if denom <= 0.0 {
    0.0
  } else {
    (out_deg - in_deg) / denom
  }
}

///|
/// Metric calculation engine for ecological reef networks
pub struct NetworkMetricsEngine {
  graph : ReefGraph
  mat : @matrix.DispersalMatrix
} derive(Debug, Eq)

///|
/// Creates a metrics engine
pub fn NetworkMetricsEngine::new(
  graph~ : ReefGraph,
  mat~ : @matrix.DispersalMatrix,
) -> NetworkMetricsEngine {
  { graph, mat }
}

///|
/// Computes PageRank Centrality for larval connectivity network
pub fn NetworkMetricsEngine::compute_pagerank(
  self : NetworkMetricsEngine,
  damping_factor? : Double = 0.85,
  max_iter? : Int = 30,
) -> Array[Double] {
  let n = self.graph.num_nodes
  if n == 0 {
    return []
  }

  let rank = Array::make(n, 1.0 / n.to_double())
  let next_rank = Array::make(n, 0.0)
  let stoch_mat = self.mat.row_normalize()

  for _ in 0..<max_iter {
    for i in 0..<n {
      let mut sum = 0.0
      for j in 0..<n {
        sum = sum + rank[j] * stoch_mat.get(j, i)
      }
      next_rank[i] = (1.0 - damping_factor) / n.to_double() +
        damping_factor * sum
    }
    for i in 0..<n {
      rank[i] = next_rank[i]
    }
  }
  rank
}

///|
/// Computes full node metric profile for node_idx
pub fn NetworkMetricsEngine::compute_node_metrics(
  self : NetworkMetricsEngine,
  idx : Int,
) -> NodeMetrics {
  let n = self.graph.num_nodes
  if idx < 0 || idx >= n {
    return {
      node_idx: idx,
      in_degree: 0.0,
      out_degree: 0.0,
      weighted_in_degree: 0.0,
      weighted_out_degree: 0.0,
      source_sink_ratio: 0.0,
      self_retention: 0.0,
      closeness_centrality: 0.0,
      betweenness_centrality: 0.0,
      stepping_stone_index: 0.0,
      pagerank_centrality: 0.0,
    }
  }

  let mut in_count = 0.0
  let mut out_count = 0.0
  let mut w_in = 0.0
  let mut w_out = 0.0

  for j in 0..<n {
    let w_ij = self.mat.get(idx, j)
    if w_ij > 0.0 {
      out_count = out_count + 1.0
      w_out = w_out + w_ij
    }

    let w_ji = self.mat.get(j, idx)
    if w_ji > 0.0 {
      in_count = in_count + 1.0
      w_in = w_in + w_ji
    }
  }

  let source_sink = compute_source_sink_ratio(w_out, w_in)
  let self_ret = self.mat.get(idx, idx)

  let mut stepping_stone = 0.0
  for i in 0..<n {
    if i != idx {
      for j in 0..<n {
        if j != idx && i != j {
          let flow_via_idx = self.mat.get(i, idx) * self.mat.get(idx, j)
          stepping_stone = stepping_stone + flow_via_idx
        }
      }
    }
  }

  let closeness = self.compute_closeness(idx)
  let betweenness = self.compute_betweenness(idx)
  let pr_array = self.compute_pagerank()
  let pr = if idx < pr_array.length() { pr_array[idx] } else { 0.0 }

  {
    node_idx: idx,
    in_degree: in_count,
    out_degree: out_count,
    weighted_in_degree: w_in,
    weighted_out_degree: w_out,
    source_sink_ratio: source_sink,
    self_retention: self_ret,
    closeness_centrality: closeness,
    betweenness_centrality: betweenness,
    stepping_stone_index: stepping_stone,
    pagerank_centrality: pr,
  }
}

///|
/// Computes Closeness Centrality for node u using Dijkstra shortest paths
fn NetworkMetricsEngine::compute_closeness(
  self : NetworkMetricsEngine,
  u : Int,
) -> Double {
  let n = self.graph.num_nodes
  let inf = 1000000000.0
  let dist = Array::make(n, inf)
  let visited = Array::make(n, false)
  dist[u] = 0.0

  for _ in 0..<n {
    let mut min_d = inf
    let mut min_idx = -1
    for i in 0..<n {
      if !visited[i] && dist[i] < min_d {
        min_d = dist[i]
        min_idx = i
      }
    }

    if min_idx == -1 {
      break
    }

    visited[min_idx] = true
    let edges = self.graph.get_out_edges(min_idx)
    for edge in edges {
      let r = 1.0 - edge.weight
      if dist[min_idx] + r < dist[edge.target_idx] {
        dist[edge.target_idx] = dist[min_idx] + r
      }
    }
  }

  let mut total_dist = 0.0
  let mut reachable = 0
  for i in 0..<n {
    if i != u && dist[i] < 100000000.0 {
      total_dist = total_dist + dist[i]
      reachable = reachable + 1
    }
  }

  if reachable == 0 || total_dist <= 0.0 {
    0.0
  } else {
    reachable.to_double() / total_dist
  }
}

///|
/// Computes Betweenness Centrality for node u
fn NetworkMetricsEngine::compute_betweenness(
  self : NetworkMetricsEngine,
  u : Int,
) -> Double {
  let n = self.graph.num_nodes
  let mut betweenness = 0.0

  for s in 0..<n {
    if s == u {
      continue
    }
    for t in 0..<n {
      if t == u || s == t {
        continue
      }
      let direct = self.mat.get(s, t)
      let via_u = self.mat.get(s, u) * self.mat.get(u, t)
      if direct + via_u > 0.0 {
        let ratio = via_u / (direct + via_u)
        betweenness = betweenness + ratio
      }
    }
  }
  betweenness
}
