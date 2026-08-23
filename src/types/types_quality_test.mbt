///|
/// Boundary tests for input validation and descriptive statistics.
test "reef validation accepts a physically plausible reef" {
  let reef = ReefNode::new(
    id=7,
    name="Reference Reef",
    location=Point2D::new(112.2, 16.8),
    area_km2=12.5,
    habitat_quality=0.85,
    buffer_radius_km=3.0,
  )
  let report = validate_reef(reef)
  assert_true(report.is_valid())
  assert_eq(report.error_count(), 0)
}

///|
test "reef validation reports every invalid numeric field" {
  let reef = ReefNode::new(
    id=-1,
    name="",
    location=Point2D::new(181.0, 91.0),
    area_km2=-2.0,
    habitat_quality=1.2,
    carrying_capacity=0.0,
    larval_production=-1.0,
    buffer_radius_km=-0.5,
  )
  let report = validate_reef(reef)
  assert_false(report.is_valid())
  assert_true(report.error_count() >= 8)
  assert_true(report.has_code("reef.id"))
  assert_true(report.has_code("reef.location"))
  assert_true(report.has_code("reef.area"))
}

///|
test "reef collection validation rejects duplicate identifiers" {
  let first = ReefNode::new(
    id=4,
    name="First",
    location=Point2D::new(110.0, 10.0),
    area_km2=4.0,
  )
  let second = ReefNode::new(
    id=4,
    name="Second",
    location=Point2D::new(111.0, 10.0),
    area_km2=4.0,
  )
  let report = validate_reefs([first, second])
  assert_false(report.is_valid())
  assert_true(report.has_code("reef.id.duplicate"))
}

///|
test "larval and flow validation handle malformed profiles" {
  let traits = LarvalTraits::new(
    species_name="",
    pld_min_days=20.0,
    pld_max_days=5.0,
    daily_mortality_rate=-0.1,
    swim_speed_m_s=-0.2,
    competency_peak_days=40.0,
    vertical_migration_depth_m=-1.0,
    thermal_optimum_celsius=28.0,
    thermal_tolerance_range=-1.0,
  )
  let traits_report = validate_larval_traits(traits)
  assert_false(traits_report.is_valid())
  assert_true(traits_report.has_code("traits.pld"))
  assert_true(traits_report.has_code("traits.mortality"))

  let bounds = BoundingBox::new(0.0, 0.0, 0.0, 1.0)
  let flow = FlowField::new(bounds~, nx=0, ny=2)
  let flow_report = validate_flow_field(flow)
  assert_false(flow_report.is_valid())
  assert_true(flow_report.has_code("flow.grid"))
  assert_true(flow_report.has_code("bounds.x"))
}

///|
test "statistics define empty singleton and quantile behavior" {
  let empty : Array[Double] = []
  assert_true(abs(mean(empty) - 0.0) < 0.000001)
  assert_true(abs(mean([1.0, 2.0, 3.0]) - 2.0) < 0.000001)
  assert_true(abs(variance([1.0]) - 0.0) < 0.000001)
  assert_true(abs(variance([1.0, 2.0, 3.0]) - 1.0) < 0.000001)
  assert_true(abs(quantile([1.0, 3.0, 2.0, 4.0], 0.5) - 2.5) < 0.000001)
  assert_true(abs(quantile([1.0, 3.0, 2.0, 4.0], -1.0) - 1.0) < 0.000001)
  assert_true(abs(quantile([1.0, 3.0, 2.0, 4.0], 2.0) - 4.0) < 0.000001)
  assert_true(abs(quantile(empty, 0.5) - 0.0) < 0.000001)
}

///|
test "confidence interval returns stable sample metadata" {
  let empty : Array[Double] = []
  let interval = confidence_interval_95([1.0, 2.0, 3.0])
  assert_eq(interval.sample_count, 3)
  assert_true(abs(interval.mean - 2.0) < 0.000001)
  assert_true(interval.lower < interval.mean)
  assert_true(interval.upper > interval.mean)

  let empty_interval = confidence_interval_95(empty)
  assert_eq(empty_interval.sample_count, 0)
  assert_true(abs(empty_interval.lower - 0.0) < 0.000001)
  assert_true(abs(empty_interval.upper - 0.0) < 0.000001)
}
