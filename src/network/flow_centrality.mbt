///|
/// Result of Edmonds-Karp Maximum Larval Flow & Minimum Cut analysis
pub struct MaxFlowResult {
  source_idx : Int
  sink_idx : Int
  max_flow : Double
  min_cut_edges : Array[(Int, Int)]
} derive(Debug, Eq)

///|
/// Creates MaxFlow Result
pub fn MaxFlowResult::new(
  source_idx~ : Int,
  sink_idx~ : Int,
  max_flow~ : Double,
  min_cut_edges~ : Array[(Int, Int)],
) -> MaxFlowResult {
  { source_idx, sink_idx, max_flow, min_cut_edges }
}

///|
/// Computes Maximum Larval Transport Capacity (Edmonds-Karp BFS Shortest Augmenting Path Algorithm)
pub fn NetworkMetricsEngine::compute_max_flow(
  self : NetworkMetricsEngine,
  source_idx : Int,
  sink_idx : Int,
) -> MaxFlowResult {
  let n = self.graph.num_nodes
  if source_idx < 0 ||
    source_idx >= n ||
    sink_idx < 0 ||
    sink_idx >= n ||
    source_idx == sink_idx {
    return MaxFlowResult::new(source_idx~, sink_idx~, max_flow=0.0, min_cut_edges=[])
  }

  let capacity = @matrix.DispersalMatrix::new(n)
  let flow = @matrix.DispersalMatrix::new(n)

  for i in 0..<n {
    for j in 0..<n {
      capacity.set(i, j, self.mat.get(i, j))
    }
  }

  let mut total_max_flow = 0.0

  while true {
    let parent = Array::make(n, -1)
    let visited = Array::make(n, false)
    let queue = [source_idx]
    visited[source_idx] = true

    let mut head = 0
    let mut reached_sink = false

    while head < queue.length() {
      let u = queue[head]
      head = head + 1

      if u == sink_idx {
        reached_sink = true
        break
      }

      for v in 0..<n {
        let residual = capacity.get(u, v) - flow.get(u, v)
        if !visited[v] && residual > 0.0001 {
          visited[v] = true
          parent[v] = u
          queue.push(v)
        }
      }
    }

    if !reached_sink {
      break
    }

    // Find bottleneck residual capacity along augmenting path
    let mut path_flow = 1000000000.0
    let mut curr = sink_idx
    while curr != source_idx {
      let prev = parent[curr]
      let residual = capacity.get(prev, curr) - flow.get(prev, curr)
      if residual < path_flow {
        path_flow = residual
      }
      curr = prev
    }

    // Update flow values along path
    curr = sink_idx
    while curr != source_idx {
      let prev = parent[curr]
      flow.set(prev, curr, flow.get(prev, curr) + path_flow)
      flow.set(curr, prev, flow.get(curr, prev) - path_flow)
      curr = prev
    }

    total_max_flow = total_max_flow + path_flow
  }

  // Find Minimum Cut edges (edges crossing from reachable set to unreachable set)
  let min_cut = []
  let reachable = Array::make(n, false)
  let queue = [source_idx]
  reachable[source_idx] = true
  let mut head = 0
  while head < queue.length() {
    let u = queue[head]
    head = head + 1
    for v in 0..<n {
      if !reachable[v] && capacity.get(u, v) - flow.get(u, v) > 0.0001 {
        reachable[v] = true
        queue.push(v)
      }
    }
  }

  for u in 0..<n {
    if reachable[u] {
      for v in 0..<n {
        if !reachable[v] && capacity.get(u, v) > 0.0 {
          min_cut.push((u, v))
        }
      }
    }
  }

  MaxFlowResult::new(
    source_idx~,
    sink_idx~,
    max_flow=total_max_flow,
    min_cut_edges=min_cut,
  )
}
