///|
/// Result of HITS (Hubs and Authorities) centrality algorithm
pub struct HITSResult {
  hub_scores : Array[Double]
  authority_scores : Array[Double]
} derive(Debug, Eq)

///|
/// Creates HITS Result
pub fn HITSResult::new(
  hub_scores~ : Array[Double],
  authority_scores~ : Array[Double],
) -> HITSResult {
  { hub_scores, authority_scores }
}

///|
/// Computes HITS Hubs (Source larval exporter) and Authorities (Sink larval importer) centrality
pub fn NetworkMetricsEngine::compute_hits_centrality(
  self : NetworkMetricsEngine,
  max_iter? : Int = 30,
) -> HITSResult {
  let n = self.graph.num_nodes
  if n == 0 {
    return HITSResult::new(hub_scores=[], authority_scores=[])
  }

  let hubs = Array::make(n, 1.0)
  let auths = Array::make(n, 1.0)
  let new_hubs = Array::make(n, 0.0)
  let new_auths = Array::make(n, 0.0)

  for _ in 0..<max_iter {
    // Update Authorities: Auth(v) = Sum_{u -> v} Hub(u) * W(u, v)
    let mut auth_norm = 0.0
    for v in 0..<n {
      let mut sum = 0.0
      for u in 0..<n {
        sum = sum + hubs[u] * self.mat.get(u, v)
      }
      new_auths[v] = sum
      auth_norm = auth_norm + sum * sum
    }
    auth_norm = @types.sqrt(auth_norm)

    let auth_scale = if auth_norm > 0.0 { 1.0 / auth_norm } else { 0.0 }
    for v in 0..<n {
      auths[v] = new_auths[v] * auth_scale
    }

    // Update Hubs: Hub(u) = Sum_{u -> v} Auth(v) * W(u, v)
    let mut hub_norm = 0.0
    for u in 0..<n {
      let mut sum = 0.0
      for v in 0..<n {
        sum = sum + auths[v] * self.mat.get(u, v)
      }
      new_hubs[u] = sum
      hub_norm = hub_norm + sum * sum
    }
    hub_norm = @types.sqrt(hub_norm)

    let hub_scale = if hub_norm > 0.0 { 1.0 / hub_norm } else { 0.0 }
    for u in 0..<n {
      hubs[u] = new_hubs[u] * hub_scale
    }
  }

  HITSResult::new(hub_scores=hubs, authority_scores=auths)
}

///|
/// Computes Eigenvector Centrality of directed reef network
pub fn NetworkMetricsEngine::compute_eigenvector_centrality(
  self : NetworkMetricsEngine,
  max_iter? : Int = 50,
) -> Array[Double] {
  let n = self.graph.num_nodes
  if n == 0 {
    return []
  }

  let x = Array::make(n, 1.0 / n.to_double())
  let x_next = Array::make(n, 0.0)

  for _ in 0..<max_iter {
    let mut norm = 0.0
    for i in 0..<n {
      let mut sum = 0.0
      for j in 0..<n {
        sum = sum + self.mat.get(j, i) * x[j]
      }
      x_next[i] = sum
      norm = norm + sum * sum
    }
    norm = @types.sqrt(norm)

    let scale = if norm > 0.0 { 1.0 / norm } else { 0.0 }
    for i in 0..<n {
      x[i] = x_next[i] * scale
    }
  }
  x
}

///|
/// Computes Local Clustering Coefficient for node u
pub fn NetworkMetricsEngine::compute_clustering_coefficient(
  self : NetworkMetricsEngine,
  u : Int,
) -> Double {
  let n = self.graph.num_nodes
  if u < 0 || u >= n {
    return 0.0
  }

  let neighbors = []
  for j in 0..<n {
    if j != u && (self.mat.get(u, j) > 0.0 || self.mat.get(j, u) > 0.0) {
      neighbors.push(j)
    }
  }

  let k = neighbors.length()
  if k < 2 {
    return 0.0
  }

  let mut links = 0.0
  for i in 0..<k {
    for j in 0..<k {
      if i != j {
        let n1 = neighbors[i]
        let n2 = neighbors[j]
        if self.mat.get(n1, n2) > 0.0 {
          links = links + 1.0
        }
      }
    }
  }

  links / (k.to_double() * (k - 1).to_double())
}

///|
/// Computes All-Pairs Shortest Path Distance Matrix using Floyd-Warshall Algorithm
pub fn NetworkMetricsEngine::compute_floyd_warshall_distances(
  self : NetworkMetricsEngine,
) -> @matrix.DispersalMatrix {
  let n = self.graph.num_nodes
  let dist = @matrix.DispersalMatrix::new(n)
  let inf = 1000000000.0

  for i in 0..<n {
    for j in 0..<n {
      if i == j {
        dist.set(i, j, 0.0)
      } else {
        let w = self.mat.get(i, j)
        if w > 0.0 {
          dist.set(i, j, 1.0 - w)
        } else {
          dist.set(i, j, inf)
        }
      }
    }
  }

  for k in 0..<n {
    for i in 0..<n {
      for j in 0..<n {
        let d_ik = dist.get(i, k)
        let d_kj = dist.get(k, j)
        if d_ik < 100000000.0 && d_kj < 100000000.0 {
          let d_ij = dist.get(i, j)
          if d_ik + d_kj < d_ij {
            dist.set(i, j, d_ik + d_kj)
          }
        }
      }
    }
  }

  dist
}
