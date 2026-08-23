///|
/// A normal-approximation 95% confidence interval for a sample mean.
pub struct ConfidenceInterval {
  mean : Double
  lower : Double
  upper : Double
  sample_count : Int
} derive(Debug, Eq)

///|
/// Returns the sample mean, or zero for an empty sample.
pub fn mean(values : Array[Double]) -> Double {
  if values.length() == 0 {
    return 0.0
  }
  let mut total = 0.0
  for value in values {
    total = total + value
  }
  total / values.length().to_double()
}

///|
/// Returns unbiased sample variance. Empty and singleton samples have variance zero.
pub fn variance(values : Array[Double]) -> Double {
  let n = values.length()
  if n < 2 {
    return 0.0
  }
  let center = mean(values)
  let mut total = 0.0
  for value in values {
    let delta = value - center
    total = total + delta * delta
  }
  total / (n - 1).to_double()
}

///|
/// Returns the sample standard deviation.
pub fn standard_deviation(values : Array[Double]) -> Double {
  sqrt(variance(values))
}

///|
fn sorted_copy(values : Array[Double]) -> Array[Double] {
  let result = Array::make(values.length(), 0.0)
  for i, value in values {
    result[i] = value
  }
  for i in 1..<result.length() {
    let key = result[i]
    let mut j = i - 1
    while j >= 0 && result[j] > key {
      result[j + 1] = result[j]
      j = j - 1
    }
    result[j + 1] = key
  }
  result
}

///|
/// Returns a linearly interpolated quantile. The probability is clamped to [0, 1].
pub fn quantile(values : Array[Double], probability : Double) -> Double {
  if values.length() == 0 {
    return 0.0
  }
  let sorted = sorted_copy(values)
  let p = if probability < 0.0 {
    0.0
  } else if probability > 1.0 {
    1.0
  } else {
    probability
  }
  let position = p * (sorted.length() - 1).to_double()
  let lower_index = position.to_int()
  let upper_index = if lower_index + 1 >= sorted.length() {
    lower_index
  } else {
    lower_index + 1
  }
  let fraction = position - lower_index.to_double()
  sorted[lower_index] * (1.0 - fraction) + sorted[upper_index] * fraction
}

///|
/// Returns a normal-approximation confidence interval for a sample mean.
pub fn confidence_interval_95(values : Array[Double]) -> ConfidenceInterval {
  let n = values.length()
  let center = mean(values)
  if n < 2 {
    { mean: center, lower: center, upper: center, sample_count: n }
  } else {
    let margin = 1.96 * standard_deviation(values) / sqrt(n.to_double())
    {
      mean: center,
      lower: center - margin,
      upper: center + margin,
      sample_count: n,
    }
  }
}

///|
/// Returns the center of the interval.
pub fn ConfidenceInterval::mean_value(self : ConfidenceInterval) -> Double {
  self.mean
}

///|
/// Returns the lower confidence bound.
pub fn ConfidenceInterval::lower_bound(self : ConfidenceInterval) -> Double {
  self.lower
}

///|
/// Returns the upper confidence bound.
pub fn ConfidenceInterval::upper_bound(self : ConfidenceInterval) -> Double {
  self.upper
}

///|
/// Returns the number of observations used to compute the interval.
pub fn ConfidenceInterval::sample_size(self : ConfidenceInterval) -> Int {
  self.sample_count
}
