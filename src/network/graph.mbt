///|
/// Edge in directed coral reef connectivity graph
pub struct GraphEdge {
  target_idx : Int
  weight : Double
  distance_km : Double
} derive(Debug, Eq)

///|
/// Creates a new graph edge
pub fn GraphEdge::new(
  target_idx~ : Int,
  weight~ : Double,
  distance_km~ : Double,
) -> GraphEdge {
  { target_idx, weight, distance_km }
}

///|
/// Directed graph representation of coral reef connectivity network
pub struct ReefGraph {
  num_nodes : Int
  reefs : Array[@types.ReefNode]
  adj : Array[Array[GraphEdge]]
} derive(Debug, Eq)

///|
/// Creates an empty reef graph
pub fn ReefGraph::new(reefs : Array[@types.ReefNode]) -> ReefGraph {
  let n = reefs.length()
  let adj = Array::make(n, [])
  for i in 0..<n {
    adj[i] = []
  }
  { num_nodes: n, reefs, adj }
}

///|
/// Adds a directed edge from u to v
pub fn ReefGraph::add_edge(
  self : ReefGraph,
  u : Int,
  v : Int,
  weight : Double,
  distance_km : Double,
) -> Unit {
  if u >= 0 && u < self.num_nodes && v >= 0 && v < self.num_nodes {
    self.adj[u].push(GraphEdge::new(target_idx=v, weight~, distance_km~))
  }
}

///|
/// Gets outbound edges from node u
pub fn ReefGraph::get_out_edges(self : ReefGraph, u : Int) -> Array[GraphEdge] {
  if u >= 0 && u < self.num_nodes {
    self.adj[u]
  } else {
    []
  }
}

///|
/// Constructs directed graph from DispersalMatrix
pub fn ReefGraph::from_dispersal_matrix(
  reefs : Array[@types.ReefNode],
  mat : @matrix.DispersalMatrix,
  threshold? : Double = 0.001,
) -> ReefGraph {
  let graph = ReefGraph::new(reefs)
  let n = reefs.length()
  for i in 0..<n {
    for j in 0..<n {
      let w = mat.get(i, j)
      if w >= threshold {
        let dist = reefs[i].distance_to(reefs[j])
        graph.add_edge(i, j, w, dist)
      }
    }
  }
  graph
}
