///|
/// Ocean current flow field grid
pub struct FlowField {
  bounds : BoundingBox
  nx : Int
  ny : Int
  u_grid : Array[Double]
  v_grid : Array[Double]
  diffusion_coeff : Double
} derive(Debug, Eq)

///|
/// Creates a uniform or synthetic flow field grid
pub fn FlowField::new(
  bounds~ : BoundingBox,
  nx~ : Int,
  ny~ : Int,
  diffusion_coeff? : Double = 10.0,
) -> FlowField {
  let count = nx * ny
  let u_grid = Array::make(count, 0.0)
  let v_grid = Array::make(count, 0.0)
  { bounds, nx, ny, u_grid, v_grid, diffusion_coeff }
}

///|
/// Gets grid linear index from cell (ix, iy)
fn FlowField::index(self : FlowField, ix : Int, iy : Int) -> Int {
  iy * self.nx + ix
}

///|
/// Sets velocity vector at grid cell (ix, iy)
pub fn FlowField::set_velocity(
  self : FlowField,
  ix : Int,
  iy : Int,
  vel : Vector2D,
) -> Unit {
  if ix >= 0 && ix < self.nx && iy >= 0 && iy < self.ny {
    let idx = self.index(ix, iy)
    self.u_grid[idx] = vel.u
    self.v_grid[idx] = vel.v
  }
}

///|
/// Samples velocity vector at arbitrary spatial coordinate (x, y) using bilinear interpolation
pub fn FlowField::sample_velocity(self : FlowField, p : Point2D) -> Vector2D {
  if !self.bounds.contains(p) {
    return Vector2D::new(0.0, 0.0)
  }

  let rx = (p.x - self.bounds.min_x) / (self.bounds.max_x - self.bounds.min_x)
  let ry = (p.y - self.bounds.min_y) / (self.bounds.max_y - self.bounds.min_y)

  let fx = rx * (self.nx - 1).to_double()
  let fy = ry * (self.ny - 1).to_double()

  let ix = fx.to_int()
  let iy = fy.to_int()

  let ix1 = if ix + 1 < self.nx { ix + 1 } else { ix }
  let iy1 = if iy + 1 < self.ny { iy + 1 } else { iy }

  let tx = fx - ix.to_double()
  let ty = fy - iy.to_double()

  let u00 = self.u_grid[self.index(ix, iy)]
  let u10 = self.u_grid[self.index(ix1, iy)]
  let u01 = self.u_grid[self.index(ix, iy1)]
  let u11 = self.u_grid[self.index(ix1, iy1)]

  let v00 = self.v_grid[self.index(ix, iy)]
  let v10 = self.v_grid[self.index(ix1, iy)]
  let v01 = self.v_grid[self.index(ix, iy1)]
  let v11 = self.v_grid[self.index(ix1, iy1)]

  let u_interp = (1.0 - tx) * (1.0 - ty) * u00 +
    tx * (1.0 - ty) * u10 +
    (1.0 - tx) * ty * u01 +
    tx * ty * u11
  let v_interp = (1.0 - tx) * (1.0 - ty) * v00 +
    tx * (1.0 - ty) * v10 +
    (1.0 - tx) * ty * v01 +
    tx * ty * v11

  Vector2D::new(u_interp, v_interp)
}

///|
/// Generates a synthetic coastal jet current with mesoscale eddies
pub fn FlowField::generate_coastal_jet(
  bounds~ : BoundingBox,
  nx~ : Int,
  ny~ : Int,
  jet_speed? : Double = 0.5,
) -> FlowField {
  let field = FlowField::new(bounds~, nx~, ny~, diffusion_coeff=15.0)
  let center = bounds.center()
  for iy in 0..<ny {
    for ix in 0..<nx {
      let rx = ix.to_double() / (nx - 1).to_double()
      let ry = iy.to_double() / (ny - 1).to_double()
      let px = bounds.min_x + rx * (bounds.max_x - bounds.min_x)
      let py = bounds.min_y + ry * (bounds.max_y - bounds.min_y)

      let dy = py - center.y
      let u_jet = jet_speed * exp(-dy * dy / 2.0)

      let dx = px - center.x
      let dist = sqrt(dx * dx + dy * dy)
      let u_eddy = -0.2 * dy / (dist + 0.1)
      let v_eddy = 0.2 * dx / (dist + 0.1)

      field.set_velocity(ix, iy, Vector2D::new(u_jet + u_eddy, v_eddy))
    }
  }
  field
}

///|
/// 3D Oceanic Flow Field Grid with depth layers
pub struct FlowField3D {
  bounds : BoundingBox3D
  nx : Int
  ny : Int
  nz : Int
  u_grid : Array[Double]
  v_grid : Array[Double]
  w_grid : Array[Double]
  diffusion_coeff : Double
} derive(Debug, Eq)

///|
/// Creates 3D Flow Field Grid
pub fn FlowField3D::new(
  bounds~ : BoundingBox3D,
  nx~ : Int,
  ny~ : Int,
  nz~ : Int,
  diffusion_coeff? : Double = 10.0,
) -> FlowField3D {
  let count = nx * ny * nz
  {
    bounds,
    nx,
    ny,
    nz,
    u_grid: Array::make(count, 0.0),
    v_grid: Array::make(count, 0.0),
    w_grid: Array::make(count, 0.0),
    diffusion_coeff,
  }
}

///|
/// Samples 3D velocity vector at point p
pub fn FlowField3D::sample_velocity(
  self : FlowField3D,
  p : Point3D,
) -> Vector3D {
  if !self.bounds.contains(p) {
    return Vector3D::new(0.0, 0.0, 0.0)
  }
  let rx = (p.x - self.bounds.min_x) / (self.bounds.max_x - self.bounds.min_x)
  let ry = (p.y - self.bounds.min_y) / (self.bounds.max_y - self.bounds.min_y)

  // Surface velocity attenuation with depth: exp(-z / 20.0)
  let depth_factor = exp(-p.z / 20.0)
  let u_surf = 0.5 * (1.0 - ry)
  let v_surf = 0.2 * rx

  Vector3D::new(u_surf * depth_factor, v_surf * depth_factor, -0.0001)
}

///|
/// Calculates M2 tidal current vector oscillation at time_hours
pub fn compute_m2_tidal_velocity(
  time_hours : Double,
  amplitude_u? : Double = 0.3,
  amplitude_v? : Double = 0.2,
  phase_shift? : Double = 0.5,
) -> Vector2D {
  let pi = 3.14159265358979323846
  let period_m2 = 12.42 // M2 semi-diurnal tidal period in hours
  let omega = 2.0 * pi / period_m2
  let u_tide = amplitude_u * sin(omega * time_hours)
  let v_tide = amplitude_v * cos(omega * time_hours + phase_shift)
  Vector2D::new(u_tide, v_tide)
}

///|
/// Computes Ekman surface wind drift vector (3% of wind speed, 45 deg deflection in NH)
pub fn compute_ekman_wind_drift(
  wind_speed_u : Double,
  wind_speed_v : Double,
) -> Vector2D {
  let wind_mag = sqrt(wind_speed_u * wind_speed_u + wind_speed_v * wind_speed_v)
  if wind_mag <= 0.0 {
    return Vector2D::new(0.0, 0.0)
  }
  let drift_speed = 0.03 * wind_mag
  let wind_angle = atan2(wind_speed_v, wind_speed_u)
  // Deflect 45 degrees clockwise in Northern Hemisphere (-pi/4)
  let pi = 3.14159265358979323846
  let drift_angle = wind_angle - pi / 4.0
  Vector2D::new(drift_speed * cos(drift_angle), drift_speed * sin(drift_angle))
}
