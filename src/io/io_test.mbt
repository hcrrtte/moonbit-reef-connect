///|
/// Unit tests for JSON/CSV/GeoJSON/HTML export and executive report generator
test "json and csv export for reefs and matrix" {
  let r1 = @types.ReefNode::new(
    id=1,
    name="Reef A",
    location=@types.Point2D::new(100.0, 10.0),
    area_km2=5.0,
  )
  let r2 = @types.ReefNode::new(
    id=2,
    name="Reef B",
    location=@types.Point2D::new(101.0, 10.0),
    area_km2=10.0,
  )

  let json_str = export_reefs_json([r1, r2])
  assert_true(json_str.length() > 0)

  let mat = @matrix.DispersalMatrix::new(2)
  mat.set(0, 1, 0.7)

  let csv_str = export_matrix_csv(mat)
  assert_true(csv_str.length() > 0)

  let geojson_str = export_reefs_geojson([r1, r2])
  assert_true(geojson_str.length() > 0)

  let network_geojson = export_network_geojson([r1, r2], mat)
  assert_true(network_geojson.length() > 0)
}

///|
test "executive report and html dashboard generation" {
  let r1 = @types.ReefNode::new(
    id=1,
    name="Paracel A",
    location=@types.Point2D::new(111.0, 16.0),
    area_km2=12.0,
  )
  let mat = @matrix.DispersalMatrix::new(1)
  mat.set(0, 0, 0.5)

  let mpa_set = @mpa.MPACandidateSet::new(
    selected_node_indices=[0],
    total_area_km2=12.0,
    network_retention_score=0.5,
    fitness_score=0.5,
  )

  let stress = @mpa.NetworkStressReport::new(
    baseline_connectivity=0.5,
    disturbed_connectivity=0.5,
    retention_ratio=1.0,
    critical_vulnerable_nodes=[],
  )

  let report = generate_executive_report([r1], mat, mpa_set, stress)
  assert_true(report.length() > 100)

  let html_dash = generate_html_dashboard([r1], mat, mpa_set)
  assert_true(html_dash.length() > 200)
}
