///|
/// Result of a shortest directed path search through the reef graph.
pub struct PathResult {
  source_idx : Int
  target_idx : Int
  total_distance_km : Double
  path : Array[Int]
  reachable : Bool
} derive(Debug, Eq)

///|
/// Number of directed edges in the selected route.
pub fn PathResult::hop_count(self : PathResult) -> Int {
  if self.path.length() == 0 {
    0
  } else {
    self.path.length() - 1
  }
}

///|
/// Returns the path's node sequence, preserving the search result.
pub fn PathResult::nodes(self : PathResult) -> Array[Int] {
  self.path
}

///|
/// Dijkstra shortest path over the graph's physical edge distances.
///
/// Edges with negative distances are ignored because they cannot represent a
/// geographic route. Invalid endpoints and disconnected targets return an
/// explicit unreachable result rather than indexing outside the graph.
pub fn compute_weighted_path(
  graph : ReefGraph,
  source_idx : Int,
  target_idx : Int,
) -> PathResult {
  let n = graph.num_nodes
  if source_idx < 0 || source_idx >= n || target_idx < 0 || target_idx >= n {
    return {
      source_idx,
      target_idx,
      total_distance_km: 0.0,
      path: [],
      reachable: false,
    }
  }

  let distances = Array::make(n, 1000000000000.0)
  let previous = Array::make(n, -1)
  let visited = Array::make(n, false)
  distances[source_idx] = 0.0

  for _ in 0..<n {
    let mut current = -1
    let mut best_distance = 1000000000000.0
    for i in 0..<n {
      if !visited[i] && distances[i] < best_distance {
        current = i
        best_distance = distances[i]
      }
    }
    if current == -1 {
      break
    }
    visited[current] = true
    for edge in graph.adj[current] {
      if edge.distance_km >= 0.0 {
        let candidate = distances[current] + edge.distance_km
        if candidate < distances[edge.target_idx] {
          distances[edge.target_idx] = candidate
          previous[edge.target_idx] = current
        }
      }
    }
  }

  if !visited[target_idx] {
    return {
      source_idx,
      target_idx,
      total_distance_km: 0.0,
      path: [],
      reachable: false,
    }
  }

  let reverse_path = []
  let mut cursor = target_idx
  while cursor != -1 {
    reverse_path.push(cursor)
    if cursor == source_idx {
      break
    }
    cursor = previous[cursor]
  }

  let path = []
  for i in 0..<reverse_path.length() {
    path.push(reverse_path[reverse_path.length() - i - 1])
  }
  {
    source_idx,
    target_idx,
    total_distance_km: distances[target_idx],
    path,
    reachable: true,
  }
}

///|
/// Breadth-first reachability summary for a directed reef graph.
pub struct ReachabilitySummary {
  source_idx : Int
  total_nodes : Int
  reachable_count : Int
  max_hops : Int
  average_hops : Double
  reached_nodes : Array[Int]
} derive(Debug, Eq)

///|
/// Computes the nodes reachable within an optional hop budget.
pub fn compute_reachability(
  graph : ReefGraph,
  source_idx : Int,
  max_hops? : Int = -1,
) -> ReachabilitySummary {
  let n = graph.num_nodes
  if source_idx < 0 || source_idx >= n {
    return {
      source_idx,
      total_nodes: n,
      reachable_count: 0,
      max_hops: 0,
      average_hops: 0.0,
      reached_nodes: [],
    }
  }

  let distance = Array::make(n, -1)
  let queue = []
  distance[source_idx] = 0
  queue.push(source_idx)
  let mut head = 0
  while head < queue.length() {
    let current = queue[head]
    head = head + 1
    let next_hop = distance[current] + 1
    if max_hops >= 0 && next_hop > max_hops {
      continue
    }
    for edge in graph.adj[current] {
      let target = edge.target_idx
      if distance[target] == -1 {
        distance[target] = next_hop
        queue.push(target)
      }
    }
  }

  let reached_nodes = []
  let mut hop_sum = 0
  let mut observed_max = 0
  for i in 0..<n {
    if distance[i] >= 0 {
      reached_nodes.push(i)
      hop_sum = hop_sum + distance[i]
      if distance[i] > observed_max {
        observed_max = distance[i]
      }
    }
  }
  let count = reached_nodes.length()
  let average = if count > 0 {
    hop_sum.to_double() / count.to_double()
  } else {
    0.0
  }
  {
    source_idx,
    total_nodes: n,
    reachable_count: count,
    max_hops: observed_max,
    average_hops: average,
    reached_nodes,
  }
}
