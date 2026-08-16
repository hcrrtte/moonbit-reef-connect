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
