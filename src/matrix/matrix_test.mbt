///|
/// Unit tests for dispersal matrices, sparse CSR, hydro distance, eigensystems, markov chains, and LU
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

  let entropy = mat.connectivity_entropy(0)
  assert_true(entropy > 0.0)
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

  assert_true(@types.abs(y[0] - 1.6) < 0.000001)
  assert_true(@types.abs(y[1] - 1.5) < 0.000001)
  assert_true(@types.abs(y[2] - 0.9) < 0.000001)

  let csr_t = csr.transpose()
  let y_t = csr_t.multiply_vector(vec)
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

///|
test "jacobi eigensystem and qr decomposition" {
  let mat = DispersalMatrix::new(2)
  mat.set(0, 0, 2.0)
  mat.set(0, 1, 1.0)
  mat.set(1, 0, 1.0)
  mat.set(1, 1, 2.0)

  let es = compute_jacobi_eigensystem(mat)
  assert_true(es.eigenvalues.length() == 2)

  let qr = compute_qr_decomposition(mat)
  assert_true(qr.r.get(0, 0) > 0.0)
}

///|
test "matrix inverse and markov chain absorption" {
  let mat = DispersalMatrix::new(2)
  mat.set(0, 0, 2.0)
  mat.set(0, 1, 0.0)
  mat.set(1, 0, 0.0)
  mat.set(1, 1, 4.0)

  let inv = compute_matrix_inverse(mat)
  assert_true(@types.abs(inv.get(0, 0) - 0.5) < 0.000001)
  assert_true(@types.abs(inv.get(1, 1) - 0.25) < 0.000001)

  let t_mat = DispersalMatrix::new(3)
  t_mat.set(0, 1, 0.5)
  t_mat.set(0, 2, 0.5)
  t_mat.set(1, 2, 1.0)
  t_mat.set(2, 2, 1.0)

  let mc = compute_absorbing_markov_chain(t_mat, [2])
  assert_true(mc.fundamental_matrix.num_reefs == 2)
}

///|
test "lu decomposition and linear system solver" {
  let mat = DispersalMatrix::new(2)
  mat.set(0, 0, 4.0)
  mat.set(0, 1, 3.0)
  mat.set(1, 0, 6.0)
  mat.set(1, 1, 3.0)

  let lu = compute_lu_decomposition(mat)
  let b = [7.0, 9.0]
  let x = solve_linear_system_lu(lu, b)

  assert_true(@types.abs(x[0] - 1.0) < 0.0001)
  assert_true(@types.abs(x[1] - 1.0) < 0.0001)
}
