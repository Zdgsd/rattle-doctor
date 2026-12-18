# Changelog

All notable changes to this project, newest first. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow
[semver](https://semver.org/).

**Convention: every change to this repo lands with an entry here.** Not a
suggestion — if it changes behavior, docs, or tooling, it gets a line.

## [Unreleased]

### Added

- `ci.yml` — syntax gate, doctor smoke test, and shellcheck on every push/PR.
- `rig.yml` — full container rig run on a nightly schedule and manual dispatch.
- Repo topics, `v0.1.0` tag, and a release with the script attached as an asset.

### Changed

- README: "Help wanted" section — run it, transcribe, translate, fix.
- `rig-log.txt`: complete end-to-end rig transcript, including the first-run
  smoke finding (`antt check` on a native-extensions fixture needs
  `"native-extensions": ["nat"]` or `--allow-native-ext nat`).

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

[Unreleased]: https://github.com/Zdgsd/rattle-doctor/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/Zdgsd/rattle-doctor/releases/tag/v0.1.0
