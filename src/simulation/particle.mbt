///|
/// Current lifecycle status of a drifting larval particle
pub enum ParticleState {
  Drifting
  Competent
  Settled(Int)
  Dead
  OutOfBounds
} derive(Debug, Eq)

///|
/// Larval particle representation for Monte Carlo drift simulations
pub struct Particle {
  id : Int
  source_reef_id : Int
  mut location : @types.Point2D
  mut age_hours : Double
  mut state : ParticleState
  traits : @types.LarvalTraits
  mut location_3d : @types.Point3D
} derive(Debug, Eq)

///|
/// Spawns a new larval particle at a source reef location
pub fn Particle::new(
  id~ : Int,
  source_reef_id~ : Int,
  location~ : @types.Point2D,
  traits~ : @types.LarvalTraits,
) -> Particle {
  let loc_3d = @types.Point3D::new(location.x, location.y, 2.0)
  {
    id,
    source_reef_id,
    location,
    age_hours: 0.0,
    state: Drifting,
    traits,
    location_3d: loc_3d,
  }
}

///|
/// Gets particle location
pub fn Particle::get_location(self : Particle) -> @types.Point2D {
  self.location
}

///|
/// Gets particle 3D location
pub fn Particle::get_location_3d(self : Particle) -> @types.Point3D {
  self.location_3d
}

///|
/// Gets particle age hours
pub fn Particle::get_age_hours(self : Particle) -> Double {
  self.age_hours
}

///|
/// Sets particle age in hours
pub fn Particle::set_age_hours(self : Particle, age_hours : Double) -> Unit {
  self.age_hours = age_hours
}

///|
/// Gets particle state
pub fn Particle::get_state(self : Particle) -> ParticleState {
  self.state
}

///|
/// Sets particle state
pub fn Particle::set_state(self : Particle, state : ParticleState) -> Unit {
  self.state = state
}

///|
/// Linear pseudo-random generator state for particle diffusion noise
pub struct RandomGen {
  mut seed : Int
} derive(Debug, Eq)

///|
/// Creates a random generator with initial seed
pub fn RandomGen::new(seed : Int) -> RandomGen {
  { seed, }
}

///|
/// Generates next pseudo-random integer
pub fn RandomGen::next_int(self : RandomGen) -> Int {
  self.seed = (self.seed * 1103515245 + 12345) & 0x7fffffff
  self.seed
}

///|
/// Generates next uniform random double in [0, 1)
pub fn RandomGen::next_double(self : RandomGen) -> Double {
  self.next_int().to_double() / 2147483648.0
}

///|
/// Natural logarithm approximation helper for Box-Muller transform
pub fn ln_or_approx(val : Double) -> Double {
  if val <= 0.0 {
    -20.0
  } else {
    let y = (val - 1.0) / (val + 1.0)
    let y2 = y * y
    2.0 * y * (1.0 + y2 / 3.0 + y2 * y2 / 5.0 + y2 * y2 * y2 / 7.0)
  }
}

///|
/// Generates pseudo-random Gaussian noise sample using Box-Muller transform
pub fn RandomGen::next_gaussian(self : RandomGen) -> Double {
  let u1 = self.next_double()
  let u2 = self.next_double()
  let safe_u1 = if u1 < 0.0000000001 { 0.0000000001 } else { u1 }
  let r = @types.sqrt(-2.0 * @types.exp(ln_or_approx(safe_u1)))
  r * @types.cos(2.0 * 3.14159265358979323846 * u2)
}

///|
/// Performs 4th-Order Runge-Kutta (RK4) advection step with random turbulent diffusion
pub fn Particle::step_rk4(
  self : Particle,
  flow : @types.FlowField,
  dt_hours : Double,
  rng : RandomGen,
) -> Unit {
  match self.state {
    Dead | Settled(_) | OutOfBounds => return
    _ => ()
  }

  let dt_sec = dt_hours * 3600.0
  let m_per_deg = 111000.0

  let p0 = self.location
  let v1 = flow.sample_velocity(p0)

  let p1 = @types.Point2D::new(
    p0.x + v1.u * (dt_sec / 2.0) / m_per_deg,
    p0.y + v1.v * (dt_sec / 2.0) / m_per_deg,
  )
  let v2 = flow.sample_velocity(p1)

  let p2 = @types.Point2D::new(
    p0.x + v2.u * (dt_sec / 2.0) / m_per_deg,
    p0.y + v2.v * (dt_sec / 2.0) / m_per_deg,
  )
  let v3 = flow.sample_velocity(p2)

  let p3 = @types.Point2D::new(
    p0.x + v3.u * dt_sec / m_per_deg,
    p0.y + v3.v * dt_sec / m_per_deg,
  )
  let v4 = flow.sample_velocity(p3)

  let u_avg = (v1.u + 2.0 * v2.u + 2.0 * v3.u + v4.u) / 6.0
  let v_avg = (v1.v + 2.0 * v2.v + 2.0 * v3.v + v4.v) / 6.0

  let diff_scale = @types.sqrt(2.0 * flow.diffusion_coeff * dt_sec)
  let diff_x = diff_scale * rng.next_gaussian() / m_per_deg
  let diff_y = diff_scale * rng.next_gaussian() / m_per_deg

  let new_x = p0.x + u_avg * dt_sec / m_per_deg + diff_x
  let new_y = p0.y + v_avg * dt_sec / m_per_deg + diff_y
  let new_loc = @types.Point2D::new(new_x, new_y)

  // 3D DVM vertical migration component
  let hour_of_day = self.age_hours -
    (self.age_hours / 24.0).to_int().to_double() * 24.0
  let target_depth = self.traits.target_dvm_depth(hour_of_day)
  let cur_z = self.location_3d.z
  let new_z = cur_z + (target_depth - cur_z) * 0.1

  self.location = new_loc
  self.location_3d = @types.Point3D::new(new_x, new_y, new_z)
  self.age_hours = self.age_hours + dt_hours

  if !flow.bounds.contains(new_loc) {
    self.state = OutOfBounds
  }
}
