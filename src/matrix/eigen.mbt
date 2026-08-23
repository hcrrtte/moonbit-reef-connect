///|
/// Jacobi Eigenvalue Algorithm for symmetric dispersal connectivity matrices
pub struct EigenSystemResult {
  eigenvalues : Array[Double]
  eigenvectors : DispersalMatrix
} derive(Debug, Eq)

///|
/// Creates Eigensystem Result
pub fn EigenSystemResult::new(
  eigenvalues~ : Array[Double],
  eigenvectors~ : DispersalMatrix,
) -> EigenSystemResult {
  { eigenvalues, eigenvectors }
}

///|
/// Solves eigenvalues and eigenvectors using Jacobi Rotation Algorithm for symmetric matrices
pub fn compute_jacobi_eigensystem(
  mat : DispersalMatrix,
  max_iter? : Int = 100,
  tolerance? : Double = 0.000001,
) -> EigenSystemResult {
  let n = mat.num_reefs
  let a = DispersalMatrix::new(n)
  let v = DispersalMatrix::new(n)

  // Copy mat to a, initialize v as Identity matrix
  for i in 0..<n {
    for j in 0..<n {
      a.set(i, j, mat.get(i, j))
      if i == j {
        v.set(i, j, 1.0)
      } else {
        v.set(i, j, 0.0)
      }
    }
  }

  for _ in 0..<max_iter {
    // Find largest off-diagonal element a[p][q]
    let mut max_val = 0.0
    let mut p = 0
    let mut q = 1

    for i in 0..<n {
      for j in (i + 1)..<n {
        let abs_v = @types.abs(a.get(i, j))
        if abs_v > max_val {
          max_val = abs_v
          p = i
          q = j
        }
      }
    }

    if max_val < tolerance {
      break
    }

    let a_pp = a.get(p, p)
    let a_qq = a.get(q, q)
    let a_pq = a.get(p, q)

    let theta = if @types.abs(a_pp - a_qq) < 0.000000000001 {
      0.7853981633974483 // pi / 4
    } else {
      0.5 * @types.atan2(2.0 * a_pq, a_pp - a_qq)
    }

    let c = @types.cos(theta)
    let s = @types.sin(theta)

    // Update matrix A elements
    a.set(p, p, c * c * a_pp + s * s * a_qq + 2.0 * s * c * a_pq)
    a.set(q, q, s * s * a_pp + c * c * a_qq - 2.0 * s * c * a_pq)
    a.set(p, q, 0.0)
    a.set(q, p, 0.0)

    for i in 0..<n {
      if i != p && i != q {
        let a_ip = a.get(i, p)
        let a_iq = a.get(i, q)
        a.set(i, p, c * a_ip + s * a_iq)
        a.set(p, i, a.get(i, p))
        a.set(i, q, -s * a_ip + c * a_iq)
        a.set(q, i, a.get(i, q))
      }
    }

    // Update eigenvector matrix V
    for i in 0..<n {
      let v_ip = v.get(i, p)
      let v_iq = v.get(i, q)
      v.set(i, p, c * v_ip + s * v_iq)
      v.set(i, q, -s * v_ip + c * v_iq)
    }
  }

  let evalues = Array::make(n, 0.0)
  for i in 0..<n {
    evalues[i] = a.get(i, i)
  }

  EigenSystemResult::new(eigenvalues=evalues, eigenvectors=v)
}

///|
/// Result of QR Matrix Decomposition
pub struct QRDecompositionResult {
  q : DispersalMatrix
  r : DispersalMatrix
} derive(Debug, Eq)

///|
/// Creates QR Result
pub fn QRDecompositionResult::new(
  q~ : DispersalMatrix,
  r~ : DispersalMatrix,
) -> QRDecompositionResult {
  { q, r }
}

///|
/// Performs Gram-Schmidt QR Decomposition A = Q * R
pub fn compute_qr_decomposition(mat : DispersalMatrix) -> QRDecompositionResult {
  let n = mat.num_reefs
  let q = DispersalMatrix::new(n)
  let r = DispersalMatrix::new(n)

  // Copy matrix columns into temporary vectors
  let cols = Array::make(n, [])
  for j in 0..<n {
    let col = Array::make(n, 0.0)
    for i in 0..<n {
      col[i] = mat.get(i, j)
    }
    cols[j] = col
  }

  let q_cols = Array::make(n, [])
  for j in 0..<n {
    q_cols[j] = Array::make(n, 0.0)
  }

  for j in 0..<n {
    let v = Array::make(n, 0.0)
    for i in 0..<n {
      v[i] = cols[j][i]
    }

    for i in 0..<j {
      let mut dot = 0.0
      for k in 0..<n {
        dot = dot + q_cols[i][k] * cols[j][k]
      }
      r.set(i, j, dot)

      for k in 0..<n {
        v[k] = v[k] - dot * q_cols[i][k]
      }
    }

    let mut norm = 0.0
    for k in 0..<n {
      norm = norm + v[k] * v[k]
    }
    norm = @types.sqrt(norm)

    r.set(j, j, norm)
    let scale = if norm > 0.0 { 1.0 / norm } else { 0.0 }
    for k in 0..<n {
      q_cols[j][k] = v[k] * scale
    }
  }

  for i in 0..<n {
    for j in 0..<n {
      q.set(i, j, q_cols[j][i])
    }
  }

  QRDecompositionResult::new(q~, r~)
}
