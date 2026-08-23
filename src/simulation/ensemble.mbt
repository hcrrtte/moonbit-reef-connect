///|
/// Ensemble multi-season/multi-year simulation manager
pub struct EnsembleSimulator {
  flow_scenarios : Array[@types.FlowField]
  reefs : Array[@types.ReefNode]
  config : SimulationConfig
} derive(Debug, Eq)

///|
/// Creates Ensemble Simulator
pub fn EnsembleSimulator::new(
  flow_scenarios~ : Array[@types.FlowField],
  reefs~ : Array[@types.ReefNode],
  config? : SimulationConfig = SimulationConfig::default(),
) -> EnsembleSimulator {
  { flow_scenarios, reefs, config }
}

///|
/// Runs ensemble simulation across all ocean flow scenarios and averages connectivity
pub fn EnsembleSimulator::run_ensemble(
  self : EnsembleSimulator,
  base_seed? : Int = 100,
) -> SimulationResult {
  let num_reefs = self.reefs.length()
  let ensemble_counts = Array::make(num_reefs * num_reefs, 0)

  let mut total_p = 0
  let mut total_s = 0
  let mut total_d = 0
  let mut total_l = 0

  for idx, flow in self.flow_scenarios {
    let sim = DispersalSimulator::new(
      flow~,
      reefs=self.reefs,
      config=self.config,
    )
    let res = sim.run(seed=base_seed + idx * 37)

    total_p = total_p + res.total_particles
    total_s = total_s + res.settled_count
    total_d = total_d + res.dead_count
    total_l = total_l + res.lost_count

    for i in 0..<num_reefs {
      for j in 0..<num_reefs {
        let cell = i * num_reefs + j
        ensemble_counts[cell] = ensemble_counts[cell] +
          res.get_transition_count(i, j)
      }
    }
  }

  SimulationResult::new(
    total_particles=total_p,
    settled_count=total_s,
    dead_count=total_d,
    lost_count=total_l,
    num_reefs~,
    settled_counts=ensemble_counts,
  )
}

///|
/// 2D Spatial Dispersal Density Heatmap grid
pub struct DispersalHeatmap {
  bounds : @types.BoundingBox
  nx : Int
  ny : Int
  density : Array[Double]
} derive(Debug, Eq)

///|
/// Creates Dispersal Heatmap
pub fn DispersalHeatmap::new(
  bounds : @types.BoundingBox,
  nx : Int,
  ny : Int,
) -> DispersalHeatmap {
  let count = nx * ny
  { bounds, nx, ny, density: Array::make(count, 0.0) }
}

///|
/// Accumulates particle position into heatmap grid
pub fn DispersalHeatmap::add_particle_position(
  self : DispersalHeatmap,
  p : @types.Point2D,
  weight? : Double = 1.0,
) -> Unit {
  if !self.bounds.contains(p) {
    return
  }
  let rx = (p.x - self.bounds.min_x) / (self.bounds.max_x - self.bounds.min_x)
  let ry = (p.y - self.bounds.min_y) / (self.bounds.max_y - self.bounds.min_y)
  let ix = (rx * (self.nx - 1).to_double()).to_int()
  let iy = (ry * (self.ny - 1).to_double()).to_int()

  let safe_ix = if ix >= self.nx {
    self.nx - 1
  } else if ix < 0 {
    0
  } else {
    ix
  }
  let safe_iy = if iy >= self.ny {
    self.ny - 1
  } else if iy < 0 {
    0
  } else {
    iy
  }
  let idx = safe_iy * self.nx + safe_ix
  self.density[idx] = self.density[idx] + weight
}
