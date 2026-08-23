///|
/// Floating point math utility functions
pub fn abs(x : Double) -> Double {
  if x < 0.0 {
    -x
  } else {
    x
  }
}

///|
pub fn sqrt(x : Double) -> Double {
  if x <= 0.0 {
    0.0
  } else {
    let mut guess = if x > 1.0 { x / 2.0 } else { 1.0 }
    for _ in 0..<15 {
      guess = 0.5 * (guess + x / guess)
    }
    guess
  }
}

///|
/// Sine approximation
pub fn sin(x : Double) -> Double {
  let pi = 3.14159265358979323846
  let mut norm = x
  while norm > pi {
    norm = norm - 2.0 * pi
  }
  while norm < -pi {
    norm = norm + 2.0 * pi
  }
  let x2 = norm * norm
  norm *
  (
    1.0 -
    x2 / 6.0 +
    x2 * x2 / 120.0 -
    x2 * x2 * x2 / 5040.0 +
    x2 * x2 * x2 * x2 / 362880.0
  )
}

///|
/// Cosine approximation
pub fn cos(x : Double) -> Double {
  let pi = 3.14159265358979323846
  sin(pi / 2.0 - x)
}

///|
/// Arc tangent 2 approximation
pub fn atan2(y : Double, x : Double) -> Double {
  let pi = 3.14159265358979323846
  if x > 0.0 {
    let r = y / x
    r / (1.0 + 0.28 * r * r)
  } else if x < 0.0 && y >= 0.0 {
    let r = y / x
    r / (1.0 + 0.28 * r * r) + pi
  } else if x < 0.0 && y < 0.0 {
    let r = y / x
    r / (1.0 + 0.28 * r * r) - pi
  } else if y > 0.0 {
    pi / 2.0
  } else if y < 0.0 {
    -pi / 2.0
  } else {
    0.0
  }
}

///|
/// Exponential approximation
pub fn exp(x : Double) -> Double {
  let mut term = 1.0
  let mut sum = 1.0
  for i in 1..<=25 {
    term = term * x / i.to_double()
    sum = sum + term
  }
  sum
}

///|
/// Natural logarithm approximation
pub fn ln(x : Double) -> Double {
  if x <= 0.0 {
    -20.0
  } else {
    let y = (x - 1.0) / (x + 1.0)
    let y2 = y * y
    2.0 *
    y *
    (
      1.0 +
      y2 / 3.0 +
      y2 * y2 / 5.0 +
      y2 * y2 * y2 / 7.0 +
      y2 * y2 * y2 * y2 / 9.0
    )
  }
}

///|
/// Base 10 logarithm
pub fn log10(x : Double) -> Double {
  ln(x) / 2.30258509299404568402
}

///|
/// Power function base^exp
pub fn pow(base : Double, exponent : Double) -> Double {
  if base <= 0.0 {
    0.0
  } else {
    exp(exponent * ln(base))
  }
}

///|
/// Spatial 2D point representation (longitude/latitude or Cartesian coordinates)
pub struct Point2D {
  x : Double
  y : Double
} derive(Debug, Eq)

///|
/// Creates a new 2D Point
pub fn Point2D::new(x : Double, y : Double) -> Point2D {
  { x, y }
}

///|
/// Computes standard Euclidean distance between two points
pub fn Point2D::euclidean_distance(self : Point2D, other : Point2D) -> Double {
  let dx = self.x - other.x
  let dy = self.y - other.y
  sqrt(dx * dx + dy * dy)
}

///|
/// Converts degrees to radians
pub fn deg_to_rad(deg : Double) -> Double {
  deg * 3.14159265358979323846 / 180.0
}

///|
/// Converts radians to degrees
pub fn rad_to_deg(rad : Double) -> Double {
  rad * 180.0 / 3.14159265358979323846
}

///|
/// Computes Haversine distance in kilometers between geographic points (lon, lat)
pub fn Point2D::haversine_distance(self : Point2D, other : Point2D) -> Double {
  let r = 6371.0
  let d_lat = deg_to_rad(other.y - self.y)
  let d_lon = deg_to_rad(other.x - self.x)
  let lat1 = deg_to_rad(self.y)
  let lat2 = deg_to_rad(other.y)

  let s1 = sin(d_lat / 2.0)
  let s2 = sin(d_lon / 2.0)
  let a = s1 * s1 + cos(lat1) * cos(lat2) * s2 * s2
  let c = 2.0 * atan2(sqrt(a), sqrt(1.0 - a))
  r * c
}

///|
/// Spatial 3D point representation (longitude, latitude, depth_meters)
pub struct Point3D {
  x : Double
  y : Double
  z : Double
} derive(Debug, Eq)

///|
/// Creates a 3D Point
pub fn Point3D::new(x : Double, y : Double, z : Double) -> Point3D {
  { x, y, z }
}

///|
/// Computes 3D Euclidean distance
pub fn Point3D::euclidean_distance(self : Point3D, other : Point3D) -> Double {
  let dx = self.x - other.x
  let dy = self.y - other.y
  let dz = self.z - other.z
  sqrt(dx * dx + dy * dy + dz * dz)
}

///|
/// Converts 3D point to 2D horizontal projection
pub fn Point3D::to_2d(self : Point3D) -> Point2D {
  Point2D::new(self.x, self.y)
}

///|
/// Bounding Box representation in 2D space
pub struct BoundingBox {
  min_x : Double
  min_y : Double
  max_x : Double
  max_y : Double
} derive(Debug, Eq)

///|
/// Creates a bounding box
pub fn BoundingBox::new(
  min_x : Double,
  min_y : Double,
  max_x : Double,
  max_y : Double,
) -> BoundingBox {
  { min_x, min_y, max_x, max_y }
}

///|
/// Checks if a point is contained within the bounding box
pub fn BoundingBox::contains(self : BoundingBox, p : Point2D) -> Bool {
  p.x >= self.min_x &&
  p.x <= self.max_x &&
  p.y >= self.min_y &&
  p.y <= self.max_y
}

///|
/// Returns the center point of the bounding box
pub fn BoundingBox::center(self : BoundingBox) -> Point2D {
  Point2D::new((self.min_x + self.max_x) / 2.0, (self.min_y + self.max_y) / 2.0)
}

///|
/// Expands the bounding box by a given margin
pub fn BoundingBox::expand(self : BoundingBox, margin : Double) -> BoundingBox {
  BoundingBox::new(
    self.min_x - margin,
    self.min_y - margin,
    self.max_x + margin,
    self.max_y + margin,
  )
}

///|
/// 3D Bounding Box representation
pub struct BoundingBox3D {
  min_x : Double
  min_y : Double
  min_z : Double
  max_x : Double
  max_y : Double
  max_z : Double
} derive(Debug, Eq)

///|
/// Creates 3D Bounding Box
pub fn BoundingBox3D::new(
  min_x : Double,
  min_y : Double,
  min_z : Double,
  max_x : Double,
  max_y : Double,
  max_z : Double,
) -> BoundingBox3D {
  { min_x, min_y, min_z, max_x, max_y, max_z }
}

///|
/// Checks containment of 3D point
pub fn BoundingBox3D::contains(self : BoundingBox3D, p : Point3D) -> Bool {
  p.x >= self.min_x &&
  p.x <= self.max_x &&
  p.y >= self.min_y &&
  p.y <= self.max_y &&
  p.z >= self.min_z &&
  p.z <= self.max_z
}

///|
/// 2D Vector representation for velocities (u = zonal/east, v = meridional/north)
pub struct Vector2D {
  u : Double
  v : Double
} derive(Debug, Eq)

///|
/// Creates a new 2D velocity vector
pub fn Vector2D::new(u : Double, v : Double) -> Vector2D {
  { u, v }
}

///|
/// Vector magnitude (speed in m/s)
pub fn Vector2D::magnitude(self : Vector2D) -> Double {
  sqrt(self.u * self.u + self.v * self.v)
}

///|
/// Vector direction angle in radians
pub fn Vector2D::angle(self : Vector2D) -> Double {
  atan2(self.v, self.u)
}

///|
/// Scales vector by a scalar factor
pub fn Vector2D::scale(self : Vector2D, factor : Double) -> Vector2D {
  Vector2D::new(self.u * factor, self.v * factor)
}

///|
/// Adds two 2D vectors
pub fn Vector2D::add(self : Vector2D, other : Vector2D) -> Vector2D {
  Vector2D::new(self.u + other.u, self.v + other.v)
}

///|
/// Dot product of two 2D vectors
pub fn Vector2D::dot(self : Vector2D, other : Vector2D) -> Double {
  self.u * other.u + self.v * other.v
}

///|
/// 3D Velocity Vector (u = zonal, v = meridional, w = vertical sinking/upwelling m/s)
pub struct Vector3D {
  u : Double
  v : Double
  w : Double
} derive(Debug, Eq)

///|
/// Creates 3D Vector
pub fn Vector3D::new(u : Double, v : Double, w : Double) -> Vector3D {
  { u, v, w }
}

///|
/// 3D Vector magnitude
pub fn Vector3D::magnitude(self : Vector3D) -> Double {
  sqrt(self.u * self.u + self.v * self.v + self.w * self.w)
}

///|
/// Scales 3D vector
pub fn Vector3D::scale(self : Vector3D, factor : Double) -> Vector3D {
  Vector3D::new(self.u * factor, self.v * factor, self.w * factor)
}

///|
/// Adds two 3D vectors
pub fn Vector3D::add(self : Vector3D, other : Vector3D) -> Vector3D {
  Vector3D::new(self.u + other.u, self.v + other.v, self.w + other.w)
}

///|
/// Spatial Hash Grid for fast 2D spatial indexing of reef nodes and particles
pub struct SpatialHashGrid2D {
  cell_size : Double
  bounds : BoundingBox
  nx : Int
  ny : Int
  buckets : Array[Array[Int]]
} derive(Debug, Eq)

///|
/// Creates spatial hash grid
pub fn SpatialHashGrid2D::new(
  bounds : BoundingBox,
  cell_size : Double,
) -> SpatialHashGrid2D {
  let width = bounds.max_x - bounds.min_x
  let height = bounds.max_y - bounds.min_y
  let nx = (width / cell_size).to_int() + 1
  let ny = (height / cell_size).to_int() + 1
  let total_cells = nx * ny
  let buckets = Array::make(total_cells, [])
  for i in 0..<total_cells {
    buckets[i] = []
  }
  { cell_size, bounds, nx, ny, buckets }
}

///|
/// Gets linear cell index for point
pub fn SpatialHashGrid2D::get_cell_index(
  self : SpatialHashGrid2D,
  p : Point2D,
) -> Int {
  if !self.bounds.contains(p) {
    return -1
  }
  let ix = ((p.x - self.bounds.min_x) / self.cell_size).to_int()
  let iy = ((p.y - self.bounds.min_y) / self.cell_size).to_int()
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
  safe_iy * self.nx + safe_ix
}

///|
/// Inserts object index into spatial grid
pub fn SpatialHashGrid2D::insert(
  self : SpatialHashGrid2D,
  item_idx : Int,
  p : Point2D,
) -> Unit {
  let cell = self.get_cell_index(p)
  if cell >= 0 && cell < self.buckets.length() {
    self.buckets[cell].push(item_idx)
  }
}

///|
/// Queries nearby item indices within radius of point p
pub fn SpatialHashGrid2D::query_nearby(
  self : SpatialHashGrid2D,
  p : Point2D,
) -> Array[Int] {
  let result = []
  let cell = self.get_cell_index(p)
  if cell < 0 {
    return result
  }
  let cy = cell / self.nx
  let cx = cell % self.nx

  for dy in -1..<=1 {
    for dx in -1..<=1 {
      let nx = cx + dx
      let ny = cy + dy
      if nx >= 0 && nx < self.nx && ny >= 0 && ny < self.ny {
        let idx = ny * self.nx + nx
        for item in self.buckets[idx] {
          result.push(item)
        }
      }
    }
  }
  result
}
