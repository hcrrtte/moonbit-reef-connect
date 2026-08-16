///|
/// Formats double to string representation
pub fn double_to_string(v : Double) -> String {
  "\{v}"
}

///|
/// Formats int to string representation
pub fn int_to_string(v : Int) -> String {
  "\{v}"
}

///|
/// Exports array of ReefNode to JSON formatted string
pub fn export_reefs_json(reefs : Array[@types.ReefNode]) -> String {
  let sb = StringBuilder::new()
  sb.write_string("[\n")
  for i, reef in reefs {
    sb.write_string("  {\n")
    sb.write_string("    \"id\": \{reef.id},\n")
    sb.write_string("    \"name\": \"\{reef.name}\",\n")
    sb.write_string("    \"longitude\": \{reef.location.x},\n")
    sb.write_string("    \"latitude\": \{reef.location.y},\n")
    sb.write_string("    \"area_km2\": \{reef.area_km2},\n")
    sb.write_string("    \"habitat_quality\": \{reef.habitat_quality},\n")
    sb.write_string("    \"is_mpa\": \{reef.is_mpa}\n")
    sb.write_string("  }")
    if i < reefs.length() - 1 {
      sb.write_string(",")
    }
    sb.write_string("\n")
  }
  sb.write_string("]")
  sb.to_string()
}

///|
/// Exports DispersalMatrix to 2D JSON array string
pub fn export_matrix_json(mat : @matrix.DispersalMatrix) -> String {
  let sb = StringBuilder::new()
  let n = mat.num_reefs
  sb.write_string("{\n  \"num_reefs\": \{n},\n  \"matrix\": [\n")
  for i in 0..<n {
    sb.write_string("    [")
    for j in 0..<n {
      sb.write_string("\{mat.get(i, j)}")
      if j < n - 1 {
        sb.write_string(", ")
      }
    }
    sb.write_string("]")
    if i < n - 1 {
      sb.write_string(",")
    }
    sb.write_string("\n")
  }
  sb.write_string("  ]\n}")
  sb.to_string()
}
