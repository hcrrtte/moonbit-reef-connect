///|
/// Unit tests for spatial geometry and core types
test "point2d distance calculations" {
  let p1 = Point2D::new(110.0, 15.0)
  let p2 = Point2D::new(110.0, 16.0)

  let d_km = p1.haversine_distance(p2)
  assert_true(d_km > 105.0 && d_km < 115.0)
}

///|
test "bounding box containment" {
  let box = BoundingBox::new(100.0, 10.0, 120.0, 20.0)
  let inside = Point2D::new(110.0, 15.0)
  let outside = Point2D::new(125.0, 25.0)

  assert_true(box.contains(inside))
  assert_false(box.contains(outside))

  let center = box.center()
  assert_eq(center.x, 110.0)
  assert_eq(center.y, 15.0)
}

///|
test "vector operations" {
  let v1 = Vector2D::new(0.3, 0.4)
  assert_true(abs(v1.magnitude() - 0.5) < 0.000001)

  let v2 = v1.scale(2.0)
  assert_true(abs(v2.u - 0.6) < 0.000001)
  assert_true(abs(v2.v - 0.8) < 0.000001)

  let v3 = v1.add(v2)
  assert_true(abs(v3.u - 0.9) < 0.000001)
  assert_true(abs(v3.v - 1.2) < 0.000001)
}

///|
test "reef node output and buffer" {
  let reef = ReefNode::new(
    id=1,
    name="Paracel Reef A",
    location=Point2D::new(111.5, 16.5),
    area_km2=5.0,
    buffer_radius_km=3.0,
  )

  let test_loc = Point2D::new(111.51, 16.51)
  assert_true(reef.contains_location(test_loc))
  assert_true(reef.effective_larval_output() > 2000000.0)
}

///|
test "larval traits survival and competency" {
  let traits = LarvalTraits::acropora_default()
  let surv_0 = traits.survival_rate(0.0)
  let surv_10 = traits.survival_rate(10.0)

  assert_eq(surv_0, 1.0)
  assert_true(surv_10 < 1.0)

  let comp_before = traits.competency_probability(2.0)
  let comp_peak = traits.competency_probability(17.0)

  assert_eq(comp_before, 0.0)
  assert_true(comp_peak > 0.5)
}

///|
test "flow field sampling" {
  let box = BoundingBox::new(100.0, 10.0, 120.0, 20.0)
  let flow = FlowField::generate_coastal_jet(bounds=box, nx=10, ny=10)

  let center = box.center()
  let vel = flow.sample_velocity(center)
  assert_true(vel.u > 0.0)
}
