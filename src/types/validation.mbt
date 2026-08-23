///|
/// Severity assigned to a validation finding.
pub enum ValidationSeverity {
  Warning
  Error
} derive(Debug, Eq)

///|
/// A stable, machine-readable validation finding.
pub struct ValidationIssue {
  code : String
  severity : ValidationSeverity
  message : String
} derive(Debug, Eq)

///|
/// Creates a validation issue.
pub fn ValidationIssue::new(
  code~ : String,
  severity~ : ValidationSeverity,
  message~ : String,
) -> ValidationIssue {
  { code, severity, message }
}

///|
/// Convenience constructor for non-blocking validation findings.
pub fn ValidationIssue::warning(
  code~ : String,
  message~ : String,
) -> ValidationIssue {
  ValidationIssue::new(code~, severity=Warning, message~)
}

///|
/// Returns the stable issue code.
pub fn ValidationIssue::code(self : ValidationIssue) -> String {
  self.code
}

///|
/// Returns the issue severity.
pub fn ValidationIssue::severity(self : ValidationIssue) -> ValidationSeverity {
  self.severity
}

///|
/// Returns the human-readable issue description.
pub fn ValidationIssue::message(self : ValidationIssue) -> String {
  self.message
}

///|
/// Collection of validation findings with a derived validity flag.
pub struct ValidationReport {
  valid : Bool
  issues : Array[ValidationIssue]
} derive(Debug, Eq)

///|
/// Builds a report. Warnings do not make a report invalid; errors do.
pub fn ValidationReport::new(
  issues : Array[ValidationIssue],
) -> ValidationReport {
  let mut valid = true
  for issue in issues {
    match issue.severity {
      Error => valid = false
      Warning => ()
    }
  }
  { valid, issues }
}

///|
/// Returns whether the report contains no errors.
pub fn ValidationReport::is_valid(self : ValidationReport) -> Bool {
  self.valid
}

///|
/// Returns the number of findings.
pub fn ValidationReport::issue_count(self : ValidationReport) -> Int {
  self.issues.length()
}

///|
/// Returns the number of error findings.
pub fn ValidationReport::error_count(self : ValidationReport) -> Int {
  let mut count = 0
  for issue in self.issues {
    match issue.severity {
      Error => count = count + 1
      Warning => ()
    }
  }
  count
}

///|
/// Returns a copy of the issue list for downstream reporting.
pub fn ValidationReport::issues(
  self : ValidationReport,
) -> Array[ValidationIssue] {
  self.issues
}

///|
/// Checks whether an issue code is present.
pub fn ValidationReport::has_code(
  self : ValidationReport,
  code : String,
) -> Bool {
  for issue in self.issues {
    if issue.code == code {
      return true
    }
  }
  false
}

///|
/// Combines two reports without changing issue order.
pub fn ValidationReport::merge(
  self : ValidationReport,
  other : ValidationReport,
) -> ValidationReport {
  let combined = []
  for issue in self.issues {
    combined.push(issue)
  }
  for issue in other.issues {
    combined.push(issue)
  }
  ValidationReport::new(combined)
}

///|
/// Creates a fully explicit larval trait profile for validation and simulation.
pub fn LarvalTraits::new(
  species_name~ : String,
  pld_min_days~ : Double,
  pld_max_days~ : Double,
  daily_mortality_rate~ : Double,
  swim_speed_m_s~ : Double,
  competency_peak_days~ : Double,
  vertical_migration_depth_m~ : Double,
  thermal_optimum_celsius~ : Double,
  thermal_tolerance_range~ : Double,
) -> LarvalTraits {
  {
    species_name,
    pld_min_days,
    pld_max_days,
    daily_mortality_rate,
    swim_speed_m_s,
    competency_peak_days,
    vertical_migration_depth_m,
    thermal_optimum_celsius,
    thermal_tolerance_range,
  }
}

///|
fn is_finite(value : Double) -> Bool {
  !Double::is_nan(value) && !Double::is_inf(value)
}

///|
fn error(code : String, message : String) -> ValidationIssue {
  ValidationIssue::new(code~, severity=Error, message~)
}

///|
fn check_finite_range(
  issues : Array[ValidationIssue],
  code : String,
  value : Double,
  lower : Double,
  upper : Double,
  message : String,
) -> Unit {
  if !is_finite(value) || value < lower || value > upper {
    issues.push(error(code, message))
  }
}

///|
/// Validates a geographic bounding box.
pub fn validate_bounds(bounds : BoundingBox) -> ValidationReport {
  let issues = []
  if !is_finite(bounds.min_x) ||
    !is_finite(bounds.max_x) ||
    bounds.min_x >= bounds.max_x {
    issues.push(
      error("bounds.x", "longitude bounds must be finite and increasing"),
    )
  }
  if !is_finite(bounds.min_y) ||
    !is_finite(bounds.max_y) ||
    bounds.min_y >= bounds.max_y {
    issues.push(
      error("bounds.y", "latitude bounds must be finite and increasing"),
    )
  }
  ValidationReport::new(issues)
}

///|
/// Validates a coral reef habitat node.
pub fn validate_reef(reef : ReefNode) -> ValidationReport {
  let issues = []
  if reef.id < 0 {
    issues.push(error("reef.id", "reef id must be non-negative"))
  }
  if reef.name.length() == 0 {
    issues.push(error("reef.name", "reef name must not be empty"))
  }
  check_finite_range(
    issues,
    "reef.location",
    reef.location.x,
    -180.0,
    180.0,
    "longitude must be in [-180, 180]",
  )
  check_finite_range(
    issues,
    "reef.latitude",
    reef.location.y,
    -90.0,
    90.0,
    "latitude must be in [-90, 90]",
  )
  if !is_finite(reef.area_km2) || reef.area_km2 <= 0.0 {
    issues.push(error("reef.area", "reef area must be finite and positive"))
  }
  check_finite_range(
    issues,
    "reef.habitat_quality",
    reef.habitat_quality,
    0.0,
    1.0,
    "habitat quality must be in [0, 1]",
  )
  if !is_finite(reef.carrying_capacity) || reef.carrying_capacity <= 0.0 {
    issues.push(error("reef.capacity", "carrying capacity must be positive"))
  }
  if !is_finite(reef.larval_production) || reef.larval_production < 0.0 {
    issues.push(
      error("reef.production", "larval production must be non-negative"),
    )
  }
  if !is_finite(reef.buffer_radius_km) || reef.buffer_radius_km <= 0.0 {
    issues.push(error("reef.buffer", "buffer radius must be positive"))
  }
  if !is_finite(reef.degree_heating_weeks) || reef.degree_heating_weeks < 0.0 {
    issues.push(
      error("reef.heat_stress", "degree heating weeks must be non-negative"),
    )
  }
  check_finite_range(
    issues,
    "reef.substrate.coral",
    reef.substrate.live_coral_cover_pct,
    0.0,
    100.0,
    "live coral cover must be in [0, 100]",
  )
  check_finite_range(
    issues,
    "reef.substrate.algae",
    reef.substrate.crustose_coralline_algae_pct,
    0.0,
    100.0,
    "coralline algae cover must be in [0, 100]",
  )
  check_finite_range(
    issues,
    "reef.substrate.turf",
    reef.substrate.macroalgae_turf_pct,
    0.0,
    100.0,
    "macroalgae cover must be in [0, 100]",
  )
  check_finite_range(
    issues,
    "reef.substrate.rubble",
    reef.substrate.sand_rubble_pct,
    0.0,
    100.0,
    "sand/rubble cover must be in [0, 100]",
  )
  ValidationReport::new(issues)
}

///|
/// Validates all reef nodes in input order.
pub fn validate_reefs(reefs : Array[ReefNode]) -> ValidationReport {
  let report = ValidationReport::new([])
  let mut combined = report
  let seen_ids : Array[Int] = []
  for reef in reefs {
    combined = combined.merge(validate_reef(reef))
    let mut duplicate = false
    for seen_id in seen_ids {
      if seen_id == reef.id {
        duplicate = true
        break
      }
    }
    if duplicate {
      combined = combined.merge(
        ValidationReport::new([
          error("reef.id.duplicate", "reef ids must be unique"),
        ]),
      )
    }
    seen_ids.push(reef.id)
  }
  combined
}

///|
/// Validates the life-history parameters used by a particle simulator.
pub fn validate_larval_traits(traits : LarvalTraits) -> ValidationReport {
  let issues = []
  if traits.species_name.length() == 0 {
    issues.push(error("traits.species", "species name must not be empty"))
  }
  if !is_finite(traits.pld_min_days) ||
    !is_finite(traits.pld_max_days) ||
    traits.pld_min_days < 0.0 ||
    traits.pld_max_days <= traits.pld_min_days {
    issues.push(error("traits.pld", "PLD bounds must be finite and increasing"))
  }
  check_finite_range(
    issues,
    "traits.mortality",
    traits.daily_mortality_rate,
    0.0,
    1.0,
    "daily mortality rate must be in [0, 1]",
  )
  if !is_finite(traits.swim_speed_m_s) || traits.swim_speed_m_s < 0.0 {
    issues.push(error("traits.swim_speed", "swim speed must be non-negative"))
  }
  if !is_finite(traits.competency_peak_days) ||
    traits.competency_peak_days < traits.pld_min_days ||
    traits.competency_peak_days > traits.pld_max_days {
    issues.push(
      error("traits.competency_peak", "competency peak must be inside PLD"),
    )
  }
  if !is_finite(traits.vertical_migration_depth_m) ||
    traits.vertical_migration_depth_m < 0.0 {
    issues.push(
      error("traits.depth", "vertical migration depth must be non-negative"),
    )
  }
  if !is_finite(traits.thermal_optimum_celsius) {
    issues.push(error("traits.temperature", "thermal optimum must be finite"))
  }
  if !is_finite(traits.thermal_tolerance_range) ||
    traits.thermal_tolerance_range < 0.0 {
    issues.push(
      error("traits.tolerance", "thermal tolerance must be non-negative"),
    )
  }
  ValidationReport::new(issues)
}

///|
/// Validates a two-dimensional ocean flow field.
pub fn validate_flow_field(flow : FlowField) -> ValidationReport {
  let issues = []
  let bounds_report = validate_bounds(flow.bounds)
  for issue in bounds_report.issues() {
    issues.push(issue)
  }
  if flow.nx <= 0 || flow.ny <= 0 {
    issues.push(error("flow.grid", "flow grid dimensions must be positive"))
  } else {
    let expected = flow.nx * flow.ny
    if flow.u_grid.length() != expected || flow.v_grid.length() != expected {
      issues.push(
        error("flow.grid_size", "velocity grids must match dimensions"),
      )
    }
  }
  if !is_finite(flow.diffusion_coeff) || flow.diffusion_coeff < 0.0 {
    issues.push(
      error("flow.diffusion", "diffusion coefficient must be non-negative"),
    )
  }
  ValidationReport::new(issues)
}
