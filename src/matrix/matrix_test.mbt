///|
/// Unit tests for dispersal matrices, sparse CSR, and hydro distance
test "dispersal matrix basic operations" {
  let mat = DispersalMatrix::new(2)
  mat.set(0, 0, 0.4)
  mat.set(0, 1, 0.6)
  mat.set(1, 0, 0.2)
  mat.set(1, 1, 0.8)

  assert_eq(mat.get(0, 1), 0.6)
  assert_eq(mat.self_retention(0), 0.4)

  let norm = mat.row_normalize()
  assert_eq(norm.get(0, 0), 0.4)
  assert_eq(norm.get(0, 1), 0.6)
}

///|
test "matrix multiplication and power" {
  let mat = DispersalMatrix::new(2)
  mat.set(0, 0, 0.5)
  mat.set(0, 1, 0.5)
  mat.set(1, 0, 0.5)
  mat.set(1, 1, 0.5)

  let p2 = mat.power(2)
  assert_eq(p2.get(0, 0), 0.5)
}

///|
test "sparse csr matrix conversion and multiply" {
  let mat = DispersalMatrix::new(3)
  mat.set(0, 1, 0.8)
  mat.set(1, 2, 0.5)
  mat.set(2, 0, 0.9)

  let csr = SparseCSR::from_dense(mat, threshold=0.1)
  let vec = [1.0, 2.0, 3.0]
  let y = csr.multiply_vector(vec)

  // Y[0] = 0.8 * 2.0 = 1.6
  // Y[1] = 0.5 * 3.0 = 1.5
  // Y[2] = 0.9 * 1.0 = 0.9
  assert_true(@types.abs(y[0] - 1.6) < 0.000001)
  assert_true(@types.abs(y[1] - 1.5) < 0.000001)
  assert_true(@types.abs(y[2] - 0.9) < 0.000001)

  let csr_t = csr.transpose()
  let y_t = csr_t.multiply_vector(vec)
  // Y_t[0] = 0.9 * 3.0 = 2.7
  assert_true(@types.abs(y_t[0] - 2.7) < 0.000001)
}

///|
test "hydro distance matrix computation" {
  let box = @types.BoundingBox::new(100.0, 10.0, 120.0, 20.0)
  let flow = @types.FlowField::generate_coastal_jet(bounds=box, nx=10, ny=10)

  let r1 = @types.ReefNode::new(
    id=1,
    name="Reef 1",
    location=@types.Point2D::new(105.0, 15.0),
    area_km2=5.0,
  )
  let r2 = @types.ReefNode::new(
    id=2,
    name="Reef 2",
    location=@types.Point2D::new(115.0, 15.0),
    area_km2=5.0,
  )

  let hydro = HydroDistanceMatrix::compute([r1, r2], flow)
  assert_true(hydro.get_distance(0, 1) > 1000.0)
  assert_true(hydro.get_resistance(0, 1) > 0.0)
}
