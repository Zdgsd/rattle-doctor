# Changelog

All notable changes to this project, newest first. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow
[semver](https://semver.org/).

**Convention: every change to this repo lands with an entry here.** Not a
suggestion — if it changes behavior, docs, or tooling, it gets a line.

## [Unreleased]

### Changed

- Troubleshooting now distinguishes a quiet bootstrap from a missing compiler or a per-file write limit.

### Fixed

- The AnTT proof harness no longer swallows checker failures. It records the exact process exit code in the ledger and returns it after writing the ledger. The ledger explicitly warns that --allow-holes success is not proof completion. A fake-checker regression test runs in CI.

### Fixed

- install.sh now verifies the antt download against the release's
  antt.sha256 asset and refuses to install a mismatch (the checksum was
  decoration before). Reported in anthropics/rattle#181 by @kulijarno.

### Changed

- The doctor's Darwin rows now point at xymoxy's arm64-macos fork
  (anthropics/rattle#48): the self-hosted compiler runs natively on Apple
  Silicon there, so "use a Linux VM" is no longer the first answer.

### Added

- `harness/harness.sh` + `docs/agent-harness.md` — an AnTT-level proof-session
  harness that stores open goals in a ledger so they can be re-read after
  conversation compaction (anthropics/rattle#31). The harness preserves
  AnTT's exit status; `--allow-holes` success is not described as proof completion.
- `install.sh` — the curl-and-go installer: doctor + prebuilt AnTT into
  ~/.local/bin, compiler joins when the bootstrap lands. Tested on-host;
  the static binary verified in a bare ubuntu:22.04 container.
- `antt.sha256` checksum asset on the antt-v0.0.0 release.
- CI now syntax-checks and shellchecks every script in the repo.
- Prebuilt AnTT release (`antt-v0.0.0`): the proof assistant as a static
  musl binary — curl and run, no 12-minute build. Smoke-tested: 28
  declarations admitted on the primer toy, exit 0. README carries the
  curl-and-run snippet.
- `bench/bench.sh` — golden benchmark v0: doctor runtime, AnTT cold build,
  incremental rebuild, one proof-check on the primer toy. Rows append to
  `bench/results.md`; the canonical baseline lives in `bench/GOLDEN.md`.
- Research lab opened at `rattle-fame/research-lab/` — experiment records
  (E001 bench baseline, closed), running log, charter.
- `bench/GOLDEN.md` — golden baseline 1: doctor 55–63 ms; AnTT cold build
  12 min 51 s; incremental rebuild 76 ms; proof-check 327 ms (8-core host,
  pinned nightly pre-fetched). E001 verdict: the first run is one slow
  build, then everything is instant.
- `CONTRIBUTING.md` — ways to help, ground rules, dev loop, good first issues.
- README: live CI badge + what the CI transcripts prove.
- First-run docs: Phase B dogfood results — the `/mnt/c` check verified on
  a real WSL2 shape; ARM64 and memory rows marked analyst-verified.

## [0.1.6] - 2026-12-18

### Fixed

- The checkout-total check counts from HEAD, not the index: a failed
  Windows checkout (#42's symptom — empty index) now reads as a hard fail
  instead of a silent pass.

## [0.1.5] - 2026-12-18

### Fixed

- The deleted-files check matches staged deletions too (`D `, not just ` D`).

## [0.1.4] - 2026-12-18

### Changed

- Honest OS detection (git-bash, macOS), an Apple Silicon VM hint, and a
  #42 checkout-failure row; CI tolerates the failed Windows clone (exit 128).

## [0.1.3] - 2026-12-18

### Fixed

- Robust coreutils parse (CI runner's non-GNU `cksum`); fail-fast off, so
  doctor steps continue on error.

### Changed

- Three-way coreutils check: GNU compares, uutils warns honestly, unknown warns.

## [0.1.2] - 2026-12-18

### Added

- Deleted-files check (#42's symptom) and a CI doctor matrix across
  ubuntu/windows/macos; both new checks verified locally.

### Fixed

- `rig.sh`: the tmpfs mount needs `,exec` — docker's noexec default killed
  every downloaded binary.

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

[Unreleased]: https://github.com/Zdgsd/rattle-doctor/compare/v0.1.6...HEAD
[0.1.6]: https://github.com/Zdgsd/rattle-doctor/compare/v0.1.5...v0.1.6
[0.1.5]: https://github.com/Zdgsd/rattle-doctor/compare/v0.1.4...v0.1.5
[0.1.4]: https://github.com/Zdgsd/rattle-doctor/compare/v0.1.3...v0.1.4
[0.1.3]: https://github.com/Zdgsd/rattle-doctor/compare/v0.1.2...v0.1.3
[0.1.2]: https://github.com/Zdgsd/rattle-doctor/compare/v0.1.1...v0.1.2
[0.1.1]: https://github.com/Zdgsd/rattle-doctor/releases/tag/v0.1.1
[0.1.0]: https://github.com/Zdgsd/rattle-doctor/releases/tag/v0.1.0
