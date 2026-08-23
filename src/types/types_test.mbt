///|
/// Unit tests for spatial geometry, 3D math, demographic models, UTM projection, and core types
test "point2d and 3d distance calculations" {
  let p1 = Point2D::new(110.0, 15.0)
  let p2 = Point2D::new(110.0, 16.0)

  let d_km = p1.haversine_distance(p2)
  assert_true(d_km > 105.0 && d_km < 115.0)

  let p3d_1 = Point3D::new(0.0, 0.0, 0.0)
  let p3d_2 = Point3D::new(3.0, 4.0, 12.0)
  assert_true(abs(p3d_1.euclidean_distance(p3d_2) - 13.0) < 0.000001)
}

///|
test "bounding box containment and 3d boxes" {
  let box = BoundingBox::new(100.0, 10.0, 120.0, 20.0)
  let inside = Point2D::new(110.0, 15.0)
  let outside = Point2D::new(125.0, 25.0)

  assert_true(box.contains(inside))
  assert_false(box.contains(outside))

  let center = box.center()
  assert_eq(center.x, 110.0)
  assert_eq(center.y, 15.0)

  let box3d = BoundingBox3D::new(0.0, 0.0, 0.0, 10.0, 10.0, 50.0)
  let p3 = Point3D::new(5.0, 5.0, 20.0)
  assert_true(box3d.contains(p3))
}

///|
test "vector operations 2d and 3d" {
  let v1 = Vector2D::new(0.3, 0.4)
  assert_true(abs(v1.magnitude() - 0.5) < 0.000001)

  let v2 = v1.scale(2.0)
  assert_true(abs(v2.u - 0.6) < 0.000001)
  assert_true(abs(v2.v - 0.8) < 0.000001)

  let v3 = v1.add(v2)
  assert_true(abs(v3.u - 0.9) < 0.000001)
  assert_true(abs(v3.v - 1.2) < 0.000001)

  let v3d = Vector3D::new(1.0, 2.0, 2.0)
  assert_true(abs(v3d.magnitude() - 3.0) < 0.000001)
}

///|
test "spatial hash grid 2d queries" {
  let bounds = BoundingBox::new(100.0, 10.0, 120.0, 20.0)
  let grid = SpatialHashGrid2D::new(bounds, 2.0)

  let p1 = Point2D::new(105.0, 15.0)
  let p2 = Point2D::new(105.5, 15.2)
  let p3 = Point2D::new(118.0, 19.0)

  grid.insert(0, p1)
  grid.insert(1, p2)
  grid.insert(2, p3)

  let nearby = grid.query_nearby(p1)
  assert_true(nearby.length() >= 2)
}

///|
test "reef node demographic models and beverton holt" {
  let reef = ReefNode::new(
    id=1,
    name="Paracel Reef A",
    location=Point2D::new(111.5, 16.5),
    area_km2=5.0,
    buffer_radius_km=3.0,
  )

  let test_loc = Point2D::new(111.51, 16.51)
  assert_true(reef.contains_location(test_loc))
  assert_true(reef.effective_larval_output() > 500000.0)

  let bh_recruits = reef.beverton_holt_recruitment(50000.0)
  assert_true(bh_recruits > 0.0 && bh_recruits <= reef.carrying_capacity)
}

///|
test "larval traits survival competency and DVM" {
  let traits = LarvalTraits::acropora_default()
  let surv_0 = traits.survival_rate(0.0)
  let surv_10 = traits.survival_rate(10.0)

  assert_eq(surv_0, 1.0)
  assert_true(surv_10 < 1.0)

  let comp_before = traits.competency_probability(2.0)
  let comp_peak = traits.competency_probability(17.0)

  assert_eq(comp_before, 0.0)
  assert_true(comp_peak > 0.5)

  let depth_night = traits.target_dvm_depth(0.0)
  let depth_day = traits.target_dvm_depth(12.0)
  assert_true(depth_night >= depth_day)

  let stage_settled = traits.get_developmental_stage(15.0, is_settled=true)
  match stage_settled {
    SettledPolyp => assert_true(true)
    _ => assert_true(false)
  }
}

///|
test "flow field sampling tidal and ekman" {
  let box = BoundingBox::new(100.0, 10.0, 120.0, 20.0)
  let flow = FlowField::generate_coastal_jet(bounds=box, nx=10, ny=10)

  let center = box.center()
  let vel = flow.sample_velocity(center)
  assert_true(vel.u > 0.0)

  let m2_tide = compute_m2_tidal_velocity(6.0)
  assert_true(m2_tide.magnitude() > 0.0)

  let ekman = compute_ekman_wind_drift(10.0, 0.0)
  assert_true(ekman.magnitude() > 0.0)
}

///|
test "utm projection conversion" {
  let p = Point2D::new(112.33, 16.83)
  let utm = convert_lat_lon_to_utm(p)
  assert_true(utm.zone == 49 || utm.zone == 48)
  assert_true(utm.easting > 400000.0)
}
