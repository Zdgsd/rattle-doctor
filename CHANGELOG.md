# Changelog

All notable changes to this project, newest first. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow
[semver](https://semver.org/).

**Convention: every change to this repo lands with an entry here.** Not a
suggestion — if it changes behavior, docs, or tooling, it gets a line.

## [Unreleased]

### Added

- `bench/bench.sh` — golden benchmark v0: doctor runtime, AnTT cold build,
  incremental rebuild, one proof-check on the primer toy. Rows append to
  `bench/results.md`; the canonical baseline lives in `bench/GOLDEN.md`.
- Research lab opened at `rattle-fame/research-lab/` — experiment records
  (E001 bench baseline in progress), running log, charter.

## [0.1.1] - 2026-12-18

### Added

- CI: `ci.yml` gates every push and PR (bash syntax, doctor smoke test,
  shellcheck); `rig.yml` runs the full container rig nightly and on demand.
- Repo topics, and a `v0.1.1` release with the script attached as an asset.
- README "Help wanted" section: run it, transcribe, translate, fix.

### Changed

- Smoke test uses the documented primer path; the setup guide uses a real
  bazel target; the first-run transcript comes from a full rig run in a
  fresh ubuntu:22.04 container.
- The musl-target hint now says to add the target from inside `antt/`
  (the pinned toolchain); the doctor finds rustup in `~/.cargo/bin`.
- `rig.sh` runs with `--net=host` (the bridge container could not reach the
  mesh DNS resolver — a sandbox artifact, noted for the transcript).

## [0.1.0] - 2026-12-18

### Added

- `rattle-doctor` v0.1.0 — a 12-check readiness script for running Anthropic's
  Rattle: architecture, bash >= 4.4, coreutils >= 8.31, rustup + musl target,
  bazelisk, RAM/disk, WSL detection, ext4-vs-`/mnt/c` checkout placement, CRLF
  scan, reserved Windows names, symlinks. Inspect-only: every finding carries
  the exact fix, and nothing is written to your git config.
- `rig.sh` — end-to-end test harness: fresh `ubuntu:22.04` container, STEP 0-9
  (env doctor, toolchain install, doctor re-run, clone, repo-mode doctor, AnTT
  build, first-run smoke, bazel example).
- Docs: `README.md`, `docs/setup.md`, `docs/troubleshooting.md`,
  `docs/first-run.md`.
- `PLAN.md` — research notes and the five-phase plan.

[Unreleased]: https://github.com/Zdgsd/rattle-doctor/compare/v0.1.1...HEAD
[0.1.1]: https://github.com/Zdgsd/rattle-doctor/releases/tag/v0.1.1
[0.1.0]: https://github.com/Zdgsd/rattle-doctor/releases/tag/v0.1.0
