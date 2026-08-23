///|
/// GeoJSON exporter for GIS mapping (QGIS/ArcGIS compatibility)
pub fn export_reefs_geojson(reefs : Array[@types.ReefNode]) -> String {
  let sb = StringBuilder::new()
  sb.write_string("{\n")
  sb.write_string("  \"type\": \"FeatureCollection\",\n")
  sb.write_string("  \"features\": [\n")

  for i, reef in reefs {
    sb.write_string("    {\n")
    sb.write_string("      \"type\": \"Feature\",\n")
    sb.write_string("      \"geometry\": {\n")
    sb.write_string("        \"type\": \"Point\",\n")
    sb.write_string(
      "        \"coordinates\": [\{reef.location.x}, \{reef.location.y}]\n",
    )
    sb.write_string("      },\n")
    sb.write_string("      \"properties\": {\n")
    sb.write_string("        \"id\": \{reef.id},\n")
    sb.write_string("        \"name\": \"\{reef.name}\",\n")
    sb.write_string("        \"area_km2\": \{reef.area_km2},\n")
    sb.write_string("        \"habitat_quality\": \{reef.habitat_quality},\n")
    sb.write_string("        \"is_mpa\": \{reef.is_mpa}\n")
    sb.write_string("      }\n")
    sb.write_string("    }")
    if i < reefs.length() - 1 {
      sb.write_string(",")
    }
    sb.write_string("\n")
  }

  sb.write_string("  ]\n}")
  sb.to_string()
}

///|
/// Exports directed connectivity network edges to GeoJSON LineString Features
pub fn export_network_geojson(
  reefs : Array[@types.ReefNode],
  mat : @matrix.DispersalMatrix,
  min_weight? : Double = 0.05,
) -> String {
  let sb = StringBuilder::new()
  sb.write_string("{\n")
  sb.write_string("  \"type\": \"FeatureCollection\",\n")
  sb.write_string("  \"features\": [\n")

  let n = reefs.length()
  let mut first = true

  for i in 0..<n {
    for j in 0..<n {
      let w = mat.get(i, j)
      if w >= min_weight {
        if !first {
          sb.write_string(",\n")
        }
        first = false
        let r1 = reefs[i]
        let r2 = reefs[j]
        sb.write_string("    {\n")
        sb.write_string("      \"type\": \"Feature\",\n")
        sb.write_string("      \"geometry\": {\n")
        sb.write_string("        \"type\": \"LineString\",\n")
        sb.write_string("        \"coordinates\": [\n")
        sb.write_string("          [\{r1.location.x}, \{r1.location.y}],\n")
        sb.write_string("          [\{r2.location.x}, \{r2.location.y}]\n")
        sb.write_string("        ]\n")
        sb.write_string("      },\n")
        sb.write_string("      \"properties\": {\n")
        sb.write_string("        \"source_id\": \{r1.id},\n")
        sb.write_string("        \"dest_id\": \{r2.id},\n")
        sb.write_string("        \"dispersal_probability\": \{w}\n")
        sb.write_string("      }\n")
        sb.write_string("    }")
      }
    }
  }

  sb.write_string("\n  ]\n}")
  sb.to_string()
}
