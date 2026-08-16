///|
/// Result of ecological community / sub-population cluster detection
pub struct CommunityResult {
  node_community_map : Array[Int]
  num_communities : Int
  modularity_score : Double
} derive(Debug, Eq)

///|
/// Creates community result
pub fn CommunityResult::new(
  node_community_map~ : Array[Int],
  num_communities~ : Int,
  modularity_score~ : Double,
) -> CommunityResult {
  { node_community_map, num_communities, modularity_score }
}

///|
/// Louvain-style modularity optimization detector for identifying ecological sub-populations
pub struct LouvainCommunityDetector {
  graph : ReefGraph
  mat : @matrix.DispersalMatrix
} derive(Debug, Eq)

///|
/// Creates community detector
pub fn LouvainCommunityDetector::new(
  graph~ : ReefGraph,
  mat~ : @matrix.DispersalMatrix,
) -> LouvainCommunityDetector {
  { graph, mat }
}

///|
/// Computes network modularity score Q = sum_ij [ (A_ij - k_i * k_j / 2m) * delta(c_i, c_j) ] / 2m
pub fn LouvainCommunityDetector::compute_modularity(
  self : LouvainCommunityDetector,
  communities : Array[Int],
) -> Double {
  let n = self.graph.num_nodes
  if n == 0 {
    return 0.0
  }

  let mut m2 = 0.0
  let k = Array::make(n, 0.0)

  for i in 0..<n {
    for j in 0..<n {
      let w = self.mat.get(i, j)
      m2 = m2 + w
      k[i] = k[i] + w
    }
  }

  if m2 <= 0.0 {
    return 0.0
  }

  let mut q = 0.0
  for i in 0..<n {
    for j in 0..<n {
      if communities[i] == communities[j] {
        let a_ij = self.mat.get(i, j)
        let expected = k[i] * k[j] / m2
        q = q + (a_ij - expected)
      }
    }
  }

  q / m2
}

///|
/// Executes community detection and greedy modularity maximization
pub fn LouvainCommunityDetector::detect_communities(
  self : LouvainCommunityDetector,
  max_passes? : Int = 10,
) -> CommunityResult {
  let n = self.graph.num_nodes
  let communities = Array::make(n, 0)
  for i in 0..<n {
    communities[i] = i
  }

  let mut improved = true
  let mut pass_count = 0

  while improved && pass_count < max_passes {
    improved = false
    pass_count = pass_count + 1

    for i in 0..<n {
      let current_comm = communities[i]
      let mut best_comm = current_comm
      let mut best_q = self.compute_modularity(communities)

      // Try moving node i to neighbor communities
      for j in 0..<n {
        if i != j && communities[j] != current_comm {
          let candidate_comm = communities[j]
          communities[i] = candidate_comm
          let q_new = self.compute_modularity(communities)
          if q_new > best_q + 0.0001 {
            best_q = q_new
            best_comm = candidate_comm
            improved = true
          }
          communities[i] = current_comm
        }
      }

      communities[i] = best_comm
    }
  }

  // Renumber communities to contiguous IDs 0..num_comm-1
  let id_map = Array::make(n, -1)
  let mut comm_counter = 0
  for i in 0..<n {
    let raw_id = communities[i]
    if id_map[raw_id] == -1 {
      id_map[raw_id] = comm_counter
      comm_counter = comm_counter + 1
    }
    communities[i] = id_map[raw_id]
  }

  let final_q = self.compute_modularity(communities)
  {
    node_community_map: communities,
    num_communities: comm_counter,
    modularity_score: final_q,
  }
}
