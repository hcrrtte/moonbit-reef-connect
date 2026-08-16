///|
/// Compressed Sparse Row (CSR) matrix representation for large sparse connectivity networks
pub struct SparseCSR {
  num_rows : Int
  num_cols : Int
  row_ptr : Array[Int]
  col_indices : Array[Int]
  values : Array[Double]
} derive(Debug, Eq)

///|
/// Creates empty Sparse CSR matrix
pub fn SparseCSR::empty(num_rows : Int, num_cols : Int) -> SparseCSR {
  let row_ptr = Array::make(num_rows + 1, 0)
  { num_rows, num_cols, row_ptr, col_indices: [], values: [] }
}

///|
/// Converts a dense DispersalMatrix into Sparse CSR format by filtering values below threshold
pub fn SparseCSR::from_dense(
  mat : DispersalMatrix,
  threshold? : Double = 0.0001,
) -> SparseCSR {
  let n = mat.num_reefs
  let row_ptr = Array::make(n + 1, 0)
  let col_indices = []
  let values = []

  let mut nnz = 0
  for i in 0..<n {
    row_ptr[i] = nnz
    for j in 0..<n {
      let v = mat.get(i, j)
      if v >= threshold {
        col_indices.push(j)
        values.push(v)
        nnz = nnz + 1
      }
    }
  }
  row_ptr[n] = nnz

  { num_rows: n, num_cols: n, row_ptr, col_indices, values }
}

///|
/// Performs matrix-vector multiplication Y = A * X
pub fn SparseCSR::multiply_vector(
  self : SparseCSR,
  x : Array[Double],
) -> Array[Double] {
  let y = Array::make(self.num_rows, 0.0)
  if x.length() != self.num_cols {
    return y
  }

  for i in 0..<self.num_rows {
    let start = self.row_ptr[i]
    let end = self.row_ptr[i + 1]
    let mut sum = 0.0
    for idx in start..<end {
      let col = self.col_indices[idx]
      let val = self.values[idx]
      sum = sum + val * x[col]
    }
    y[i] = sum
  }
  y
}

///|
/// Transposes CSR matrix into a new CSR matrix
pub fn SparseCSR::transpose(self : SparseCSR) -> SparseCSR {
  let num_rows = self.num_cols
  let num_cols = self.num_rows
  let nnz = self.values.length()

  let col_counts = Array::make(num_rows, 0)
  for idx in 0..<nnz {
    let col = self.col_indices[idx]
    col_counts[col] = col_counts[col] + 1
  }

  let row_ptr = Array::make(num_rows + 1, 0)
  for i in 0..<num_rows {
    row_ptr[i + 1] = row_ptr[i] + col_counts[i]
  }

  let t_col_indices = Array::make(nnz, 0)
  let t_values = Array::make(nnz, 0.0)
  let current_pos = Array::make(num_rows, 0)
  for i in 0..<num_rows {
    current_pos[i] = row_ptr[i]
  }

  for r in 0..<self.num_rows {
    let start = self.row_ptr[r]
    let end = self.row_ptr[r + 1]
    for idx in start..<end {
      let c = self.col_indices[idx]
      let val = self.values[idx]
      let dest_pos = current_pos[c]
      t_col_indices[dest_pos] = r
      t_values[dest_pos] = val
      current_pos[c] = dest_pos + 1
    }
  }

  { num_rows, num_cols, row_ptr, col_indices: t_col_indices, values: t_values }
}
