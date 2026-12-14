# Contributing to Junction Simulator

Thank you for helping improve this MATLAB project. This guide covers setup, branch and version practices, code quality, testing, documentation, and pull requests. Contributions to a repository distributed under the MIT License are made under the MIT License as well.

## 1. Before you start

- Search existing issues and pull requests before opening a new one.
- For a bug, include the MATLAB or GNU Octave version, operating system, simulator inputs, expected behavior, actual behavior, and any relevant warning or stack trace.
- For a feature or behavior change, open an issue or discuss it with the maintainers before substantial work.
- Keep changes focused. Do not mix unrelated cleanup, formatting, physics changes, or dependency changes in one pull request.

## 2. Development setup

Requirements:

- MATLAB R2020b or newer; or GNU Octave with the Qt GUI for plotted examples
- Git
- The MATLAB or Octave working folder set to the repository root

Clone and run:

```bash
git clone https://github.com/MostafaHassan0/MATLAB---Junction-Simulator.git
cd MATLAB---Junction-Simulator
```

In MATLAB or Octave:

```matlab
JunctionSimulatorApp
```

Run the checks from any location with:

```matlab
run('tests/run_tests.m')
run('tests/run_examples.m')
```

The test script must finish with no `FAIL` lines. The example script should complete and save PNG output without errors.

## 3. Branches

- `main` is the stable, releasable branch.
- Start work from the latest `main`.
- Use a short, descriptive branch name:
  - `feature/cv-output-window`
  - `fix/graded-junction-width`
  - `docs/material-format`
  - `test/inp-offset`
- Do not commit directly to `main`.
- Rebase or merge `main` into the feature branch before opening a pull request when they have diverged.
- Delete the feature branch after its pull request is merged.
- Do not force-push shared branches. If a branch was published and you need to rewrite it, coordinate with the maintainers first.

Example:

```bash
git switch main
git pull --ff-only origin main
git switch -c fix/graded-junction-width
```

## 4. Commits

Use small, coherent commits. A commit should generally change one behavior or one related set of files.

Use imperative, descriptive commit subjects, for example:

```text
Fix graded-junction depletion width
Add InP material documentation
Test heterojunction band offsets
```

Useful prefixes are `Fix:`, `Add:`, `Update:`, `Docs:`, and `Test:`. Do not include local paths, credentials, generated machine-specific settings, or personal preset files.

## 5. MATLAB and repository style

- Match the style of the surrounding code.
- Use two or four spaces consistently within the file; do not use tabs.
- Use clear function and variable names. Follow the existing `jsim_*` naming convention for core and plot helpers.
- Keep public functions and data structures documented with a short MATLAB comment block.
- Keep numerical tolerances explicit and state units in comments or names.
- Separate physics calculations, plotting, configuration, and GUI state whenever practical.
- Preserve sign conventions and units. Check [documentation/physics-and-limits.md](documentation/physics-and-limits.md) before changing bias or charge behavior.
- Prefer existing helpers over duplicate formulas.
- Do not leave debug `fprintf`, `disp`, breakpoints, hard-coded temporary paths, or disabled code in a change.

Preserve compatibility with MATLAB R2020b and GNU Octave unless a maintainers' discussion explicitly removes or raises the supported version.

## 6. Project layout

Keep files in their existing areas:

```text
JunctionSimulatorApp.m   app entry point
core/                    physics and numerical implementation
plots/                   plotting helpers
materials/               material parameter files
presets/                 saved preset JSON files
tests/                   test and example scripts
documentation/           architecture and reference documentation
figs/                    generated example images
```

Do not add personal presets, local output, log files, or editor settings. A preset should be committed only when it is a useful maintained example. Generated PNG files should be committed only when the change intentionally updates example outputs.

When adding a material, add a clear source or reference in its comments and update [documentation/materials.md](documentation/materials.md). When changing a formula or model, update the matching page under `documentation/core/` and the limits documentation.

## 7. Tests and validation

Add or update a focused check in `tests/run_tests.m` for every behavior change that has an analytic or independently calculable result.

A good test:

- gives a fixed, reproducible input;
- checks the requested physical or structural property;
- has an explicit tolerance and unit;
- prints a descriptive `got`/`want` failure;
- is not tied to an unrelated generated figure or machine state.

Before submitting, run at least:

```matlab
run('tests/run_tests.m')
```

Also run `run('tests/run_examples.m')` when the change affects devices, plotting, materials, or saved output. Report both the MATLAB or Octave version and whether every check passed.

## 8. Documentation

Update documentation in the same pull request as the code when behavior changes. Keep these surfaces synchronized:

- README quick-start or project overview
- relevant page under `documentation/`
- MATLAB function comment header
- test documentation in `documentation/testing.md`
- preset or material examples

Do not document a feature that is not implemented. Clearly mark estimates, model limits, approximations, and unsupported behavior.

## 9. User-visible versions and releases

The project should use [Semantic Versioning](https://semver.org/) for public releases:

- `MAJOR`: incompatible API, data, preset, or model behavior
- `MINOR`: backward-compatible features
- `PATCH`: backward-compatible bug fixes

Before a release, maintainers should:

1. confirm the test suite passes in supported MATLAB and Octave environments;
2. test the app on a clean checkout;
3. verify that built-in presets load and examples complete;
4. update release notes and list known limitations;
5. add a git tag in `vMAJOR.MINOR.PATCH` format, such as `v1.2.0`;
6. publish the GitHub release from the tagged commit.

If application version information is added to the app, it must match the release tag and should be maintained in one source of truth. Backward-incompatible preset or output changes require a migration note in the release notes.

## 10. Pull requests

Before opening a pull request:

- [ ] The branch is based on current `main` ( or `latest`).
- [ ] The work is limited to one issue or feature.
- [ ] No debug code, generated output, credentials, or personal data are included.
- [ ] MATLAB or Octave test results pass.
- [ ] New and changed behavior is documented.
- [ ] Relevant documentation links and screenshots are included.
- [ ] The pull request explains the behavior before the change and after the change.

Use a clear title and include:

- purpose and issue reference, if any;
- files and subsystems changed;
- test commands and results;
- MATLAB/Octave version;
- screenshots or a short example for GUI or plot changes;
- known limitations or follow-up work.

Keep pull requests small enough to review. Maintainers may request a split, simplification, test, or documentation update before merge.

## 11. Review and merge

Reviewers should verify correctness, style, tests, documentation, compatibility, and repository cleanliness. They may decline changes that alter validated physics unexpectedly or bypass the test convention.

Merges should produce a linear, understandable history. After merge:

- delete the merged feature branch;
- verify the documentation or release impact;
- open a follow-up issue for intentional follow-up work rather than leaving it in the description of a completed change.

## 12. License

By contributing, you confirm that you have the right to submit your contribution and agree that it will be distributed under the MIT License, subject to the repository's license terms. Do not submit copied code or data without compatible redistribution rights and required attribution.
