///|
/// Universal Transverse Mercator (UTM) coordinate representation
pub struct UTMCoordinate {
  easting : Double
  northing : Double
  zone : Int
  northern_hemisphere : Bool
} derive(Debug, Eq)

///|
/// Creates UTM Coordinate
pub fn UTMCoordinate::new(
  easting~ : Double,
  northing~ : Double,
  zone~ : Int,
  northern_hemisphere? : Bool = true,
) -> UTMCoordinate {
  { easting, northing, zone, northern_hemisphere }
}

///|
/// Converts Geographic Point2D (longitude, latitude in degrees) to UTM coordinate
pub fn convert_lat_lon_to_utm(p : Point2D) -> UTMCoordinate {
  let lon = p.x
  let lat = p.y
  let zone = ((lon + 180.0) / 6.0).to_int() + 1
  let central_meridian = ((zone - 1) * 6 - 180 + 3).to_double()

  let lat_rad = deg_to_rad(lat)
  let lon_rad = deg_to_rad(lon - central_meridian)

  let a = 6378137.0 // WGS84 ellipsoid semi-major axis
  let f = 1.0 / 298.257223563
  let k0 = 0.9996

  let e2 = 2.0 * f - f * f
  let e_prime2 = e2 / (1.0 - e2)

  let n = a / sqrt(1.0 - e2 * sin(lat_rad) * sin(lat_rad))
  let t = tan_approx(lat_rad) * tan_approx(lat_rad)
  let c = e_prime2 * cos(lat_rad) * cos(lat_rad)
  let m = a *
    (
      (1.0 - e2 / 4.0 - 3.0 * e2 * e2 / 64.0) * lat_rad -
      (3.0 * e2 / 8.0 + 3.0 * e2 * e2 / 32.0) * sin(2.0 * lat_rad) +
      15.0 * e2 * e2 / 256.0 * sin(4.0 * lat_rad)
    )

  let x = k0 * n * (lon_rad + (1.0 - t + c) * lon_rad * lon_rad * lon_rad / 6.0) +
    500000.0
  let y_val = k0 *
    (
      m +
      n *
      tan_approx(lat_rad) *
      (
        lon_rad * lon_rad / 2.0 +
        (5.0 - t + 9.0 * c + 4.0 * c * c) *
        lon_rad *
        lon_rad *
        lon_rad *
        lon_rad /
        24.0
      )
    )

  let y = if lat < 0.0 { y_val + 10000000.0 } else { y_val }
  UTMCoordinate::new(
    easting=x,
    northing=y,
    zone~,
    northern_hemisphere=lat >= 0.0,
  )
}

///|
/// Tangent approximation function
fn tan_approx(x : Double) -> Double {
  sin(x) / cos(x)
}
