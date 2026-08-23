# Reef Connect Hackathon Acceptance Implementation Plan

> **For agentic workers:** Execute this plan task-by-task with TDD and verification checkpoints. Keep `osc2026-project-proposal.md` read-only and never run remote publishing commands.

**Goal:** Extend `moonbit-reef-connect` into a reproducible MoonBit scientific-computing project with more than 6,000 effective `.mbt` lines, real benchmark output, broader boundary tests, mature documentation, and acceptance-grade CI.

**Architecture:** Keep the existing seven package boundaries. Add validation/statistics to `types`, replication diagnostics to `simulation`, matrix diagnostics to `matrix`, path/resilience analysis to `network`, portfolio/Pareto/sensitivity analysis to `mpa`, and benchmark formatting/orchestration to `io` and `cli`. Cross-package orchestration stays in `cli` to avoid dependency cycles.

**Tech Stack:** MoonBit stable toolchain installed by the official installer, existing standard library only, GitHub Actions, Markdown/CSV/JSON/GeoJSON outputs.

## Global Constraints

- Do not modify `osc2026-project-proposal.md`.
- Do not run `git push`, Mooncakes publication commands, or any remote write.
- Do not add mechanical filler; every new public function must have a behavior test or be exercised by the benchmark path.
- Preserve Apache-2.0 licensing and the existing `hcrrtte/moonbit-reef-connect` module namespace.
- Use explicit seeds for all stochastic paths and record benchmark parameters and actual measured output.
- Run `moon fmt`, `moon check --deny-warn`, `moon test --deny-warn`, `moon build`, `moon info`, and source-scale checks before handoff.

---

### Task 1: Toolchain compatibility and project hygiene

**Files:**
- Modify: `src/io/html.mbt`
- Modify: `src/io/reporter.mbt`
- Modify: `moon.mod`, all affected `.mbt` and `moon.pkg` files through `moon fmt`
- Modify: `.github/workflows/test.yml`
- Test: existing package tests and formatter/interface diffs

**Interfaces:**
- Consumes: current MoonBit 0.10.9-compatible compiler and formatter.
- Produces: a warning-free source tree under the installed stable toolchain and an expanded CI workflow.

- [ ] **Step 1: Reproduce the current failure**

Run:

```text
moon check --deny-warn
moon fmt --check
```

Expected before the fix: three `to_repr` deprecation diagnostics and formatter differences. Record the paths in `progress.md`.

- [ ] **Step 2: Replace deprecated representation calls**

Change only the three interpolated calls to `Repr(value)` in `src/io/html.mbt` and `src/io/reporter.mbt`; preserve output wording and values.

- [ ] **Step 3: Apply the installed formatter**

Run `moon fmt` and review the diff. Do not hand-edit generated `_build` files. Keep the formatter’s package metadata migration only where it changes tracked source configuration.

- [ ] **Step 4: Verify the compatibility fix**

Run:

```text
moon check --deny-warn
moon build
moon test --deny-warn
moon fmt --check
moon info
```

Expected: exit code 0 for each command, no compiler warnings, and only intended generated interface changes.

- [ ] **Step 5: Upgrade CI configuration**

Rewrite `.github/workflows/test.yml` as a Linux/macOS/Windows matrix using the official stable installer, then run `moon fmt --check`, `moon check --target all --deny-warn`, `moon info`, `moon test --deny-warn`, native tests, coverage summary, and the CLI smoke command. Do not add publishing steps.

- [ ] **Step 6: Commit the verified hygiene change locally**

Use:

```text
git add src moon.mod .github/workflows/test.yml
git commit -m "ci: align project with stable MoonBit toolchain"
```

Do not stage the proposal or planning scratch files in this task.

---

### Task 2: Validation and statistics foundation

**Files:**
- Create: `src/types/validation.mbt`
- Create: `src/types/statistics.mbt`
- Create: `src/types/types_quality_test.mbt`
- Modify: `src/types/moon.pkg` only if package metadata requires it

**Interfaces:**
- Produces `ValidationSeverity`, `ValidationIssue`, `ValidationReport`, `validate_reef`, `validate_larval_traits`, `validate_flow_field`, `mean`, `variance`, `standard_deviation`, `quantile`, and `confidence_interval_95`.
- Every validator is pure with respect to its input; every statistic has defined empty/singleton behavior.

- [ ] **Step 1: Write failing tests**

Add tests for: a valid reef report, negative area, habitat quality outside `[0, 1]`, invalid coordinates, empty arrays, zero-sized flow grids, empty statistics, singleton variance, median for odd/even samples, out-of-range quantiles, and zero-denominator confidence intervals.

- [ ] **Step 2: Run the focused tests and verify RED**

Run:

```text
moon test src/types --filter 'quality'
```

Expected: the new symbols are unavailable or assertions fail for the intended missing behavior.

- [ ] **Step 3: Implement minimal validation/statistics types**

Use stable enum/struct values with machine-readable codes. Clamp no inputs silently. Return `valid=false` with an empty issue list only for valid input; preserve all discovered issues in deterministic order.

- [ ] **Step 4: Run focused GREEN tests**

Run the same filter and then `moon test src/types`. Expected: all type-package tests pass without warnings.

- [ ] **Step 5: Refactor only after green**

Extract shared finite/range checks and document boundary semantics. Re-run `moon fmt` and the focused tests.

- [ ] **Step 6: Commit locally**

```text
git add src/types
git commit -m "feat(types): add scenario validation and statistics primitives"
```

---

### Task 3: Simulation replication and matrix diagnostics

**Files:**
- Create: `src/simulation/diagnostics.mbt`
- Create: `src/simulation/replication.mbt`
- Create: `src/simulation/simulation_quality_test.mbt`
- Create: `src/matrix/diagnostics.mbt`
- Create: `src/matrix/matrix_quality_test.mbt`

**Interfaces:**
- Produces `SimulationDiagnostics`, `ReplicationSummary`, `run_replicates`, `MatrixDiagnostics`, `validate_transition_matrix`, `propagate_generations`, and `matrix_quality_score`.
- Consumes: existing `SimulationConfig`, `SimulationResult`, `DispersalSimulator`, and `DispersalMatrix`.

- [ ] **Step 1: Write failing simulation tests**

Cover zero particles, zero-duration runs, count conservation, deterministic repeated seeds, different-seed result separation where the model is stochastic, settlement/death/lost rate denominators, and empty replication arrays.

- [ ] **Step 2: Verify RED**

Run:

```text
moon test src/simulation --filter 'quality|replication|diagnostic'
```

Expected: missing API or incorrect expected behavior, not a syntax/setup error.

- [ ] **Step 3: Implement simulation diagnostics and explicit replication**

Generate seeds as `base_seed + index * 7919`, retain each `SimulationResult`, compute means and 95% intervals with the shared statistics helpers, and avoid hidden global state.

- [ ] **Step 4: Run simulation GREEN tests**

Run the focused filter and the complete simulation package tests.

- [ ] **Step 5: Write failing matrix tests**

Test negative elements, row sums within/outside tolerance, zero rows, sparse threshold equality, invalid generations, zero-dimensional matrices, and propagation on a known two-node matrix.

- [ ] **Step 6: Verify matrix RED**

Run:

```text
moon test src/matrix --filter 'quality|diagnostic|generation'
```

- [ ] **Step 7: Implement matrix diagnostics and multi-generation propagation**

Return structured fields for negative count, invalid row count, maximum row-sum error, density, and coverage. Do not mutate the source matrix during propagation.

- [ ] **Step 8: Run matrix GREEN tests and full package tests**

Run the filter and `moon test src/matrix`.

- [ ] **Step 9: Format, inspect interface changes, and commit**

```text
moon fmt
moon info
git add src/simulation src/matrix
git commit -m "feat(analytics): add simulation replication and matrix diagnostics"
```

Review any public API additions in generated `.mbti` files before committing.

---

### Task 4: Network resilience and MPA portfolio analysis

**Files:**
- Create: `src/network/pathfinding.mbt`
- Create: `src/network/resilience.mbt`
- Create: `src/network/network_quality_test.mbt`
- Create: `src/mpa/portfolio_analysis.mbt`
- Create: `src/mpa/mpa_quality_test.mbt`

**Interfaces:**
- Produces `PathResult`, `ReachabilitySummary`, `RobustnessCurve`, `compute_weighted_path`, `compute_reachability`, `simulate_ordered_failures`, `normalize_candidate`, `ParetoFrontier`, `compute_pareto_frontier`, and `compute_portfolio_sensitivity`.
- Consumes: existing `ReefGraph`, `GraphEdge`, `DispersalMatrix`, `MPAOptimizer`, `MPACandidateSet`, and `MPAConstraints`.

- [ ] **Step 1: Write failing network tests**

Cover empty graphs, self-loops, unreachable targets, equal-cost path tie breaking, duplicate failures, invalid node indices, isolated nodes, and a known chain/cycle graph.

- [ ] **Step 2: Verify RED**

Run:

```text
moon test src/network --filter 'path|reach|resilience|failure'
```

- [ ] **Step 3: Implement deterministic path and resilience analysis**

Use stable index-order tie breaking. Treat an invalid failure index as a counted issue, a repeated valid index as idempotent, and an empty failure order as a baseline-only curve.

- [ ] **Step 4: Run network GREEN tests**

Run the focused filter and all network tests.

- [ ] **Step 5: Write failing MPA tests**

Cover empty/duplicate candidates, over-budget combinations, target count zero/too large, Pareto ties, and sensitivity with a zero-weight matrix.

- [ ] **Step 6: Verify MPA RED**

Run:

```text
moon test src/mpa --filter 'portfolio|pareto|sensitivity|boundary'
```

- [ ] **Step 7: Implement portfolio normalization, Pareto filtering, and sensitivity**

Keep candidate ordering deterministic, preserve the original candidate score, and report rejected indices/reasons instead of silently dropping invalid inputs.

- [ ] **Step 8: Run MPA GREEN tests and package suites**

Run the focused filter and `moon test src/mpa`.

- [ ] **Step 9: Format, inspect interfaces, and commit**

```text
moon fmt
moon info
git add src/network src/mpa
git commit -m "feat(planning): add network resilience and MPA portfolio analysis"
```

---

### Task 5: Benchmark path, exports, and real measured data

**Files:**
- Create: `src/io/benchmark_report.mbt`
- Create: `src/cli/benchmark.mbt`
- Modify: `src/cli/cli.mbt`, `src/cli/cli_test.mbt`, `src/io/io_test.mbt`
- Create: `docs/benchmark.md`

**Interfaces:**
- Produces `run_reference_benchmark`, `render_benchmark_markdown`, and CLI command `benchmark`.
- Consumes: all prior diagnostics and the fixed Paracel/Spratly sample data; the benchmark must use explicit parameters and seeds.

- [ ] **Step 1: Write failing benchmark smoke tests**

Assert that the benchmark returns a non-empty report containing scenario name, node count, seed, matrix quality fields, resilience fields, and MPA result fields; assert empty exporter inputs remain structurally valid.

- [ ] **Step 2: Verify RED**

Run the CLI and IO focused tests. Expected: missing benchmark command/report symbols or missing report sections.

- [ ] **Step 3: Implement fixed reference benchmark**

Use 12 deterministic nodes assembled from the existing sample data, a fixed grid and flow, explicit particle count, duration, repeat count, and seed. The code must compute all reported values; no hard-coded result numbers are allowed.

- [ ] **Step 4: Run benchmark GREEN and CLI smoke tests**

Run:

```text
moon test src/cli --filter 'benchmark'
moon test src/io --filter 'benchmark|empty'
moon run src/main.mbt -- benchmark
```

- [ ] **Step 5: Measure runtime outside the program**

Use PowerShell `Measure-Command` around the exact CLI benchmark command. Record the actual toolchain version, OS, parameters, output metrics, and wall-clock measurement in `docs/benchmark.md`; label the result as one local reproducibility sample, not a universal performance claim.

- [ ] **Step 6: Commit benchmark implementation and measured report**

```text
git add src/cli src/io docs/benchmark.md
git commit -m "feat(benchmark): add reproducible reef connectivity reference run"
```

---

### Task 6: Mature README, hackathon self-audit, and final verification

**Files:**
- Modify: `README.md`
- Modify: `docs/osc2026-self-audit.md` (rename text and headings to August Hackathon acceptance scope without changing proposal)
- Modify: `task_plan.md`, `findings.md`, `progress.md`

**Interfaces:**
- Documentation only; all claims must be sourced from final command output or tracked files.

- [ ] **Step 1: Rewrite README structure**

Include project purpose, use cases, feature map, repository layout, prerequisites, commands for check/test/build/run/benchmark, output formats, reproducibility notes, compatibility, Apache-2.0 license, and contribution guidance. Remove OSC/申报人/结项/唯一贡献者/内部验收话术 and any unverified line-count or test-count claims.

- [ ] **Step 2: Update self-audit**

Use the August Hackathon charter: public MoonBit project, README, runnable example, tests, CI, build, license, traceable history, Mooncakes readiness, source-scale measurement, and AI/source/license compliance. Separate verified facts from remaining external publication steps.

- [ ] **Step 3: Run the final verification matrix**

Run and capture exit codes/output for:

```text
moon fmt --check
moon check --deny-warn
moon check --target all --deny-warn
moon build
moon test --deny-warn
moon test --target native --deny-warn
moon info
moon run src/main.mbt -- sim
moon run src/main.mbt -- benchmark
```

Also check `git diff --exit-code` after `moon info`, verify proposal hash unchanged, and calculate effective `.mbt` lines excluding `_build` and generated files as appropriate.

- [ ] **Step 4: Run the local OSC/8 月黑客松 self-review**

Use the `osc2026-guide` acceptance review scope against the local repository. Report hard blockers separately from recommendations; do not claim Mooncakes publication because the user explicitly deferred remote publishing.

- [ ] **Step 5: Perform final code review and status check**

Review the final diff for accidental proposal edits, build artifacts, stale contest language, hard-coded benchmark output, sensitive data, and untracked generated files. Confirm `git remote show origin` still reports `main` and do not push.

- [ ] **Step 6: Final local commit only if verification is clean**

```text
git add README.md docs/osc2026-self-audit.md task_plan.md findings.md progress.md
git commit -m "docs: prepare repository for August Hackathon acceptance"
```

If any required verification fails, keep the task open and record the exact failure instead of committing a success claim.
