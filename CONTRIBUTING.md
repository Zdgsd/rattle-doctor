# Contributing

rattle-doctor is a small tool with strong opinions about line endings. The contributions that matter most are the ones that shorten the first hour on a new machine.

## Ways to help

**Run it.** The most valuable contribution is a transcript from a machine the doctor hasn't seen: a real WSL2 box, an ARM64 laptop, a low-RAM machine, a Git-for-Windows-native setup. Paste the output into [issue #1](https://github.com/Zdgsd/rattle-doctor/issues/1) verbatim. Unedited output beats edited prose every time.

**Report surprises.** A wrong ✓ or a missing ✗ is a bug. Open an issue with the machine's shape (OS, WSL1/WSL2/native, arch, RAM) and what the doctor said.

**Add a check.** Every check row cites its source: Rattle's README, bootstrap.sh, or an issue. When a new Rattle release changes a requirement, the doctor should learn it. Open a PR with the check and the citation.

**Translate.** The docs are English-only. A Chinese-speaking community is already asking ([anthropics/rattle#10](https://github.com/anthropics/rattle/issues/10)); Spanish, Japanese and Portuguese welcome too.

## Ground rules

- The doctor **inspects, never mutates**. It reports what's wrong and the exact fix; it doesn't rewrite your git config. Keep it that way.
- No dependencies beyond coreutils and bash. If a check needs something else, it belongs in the setup guide, not the script.
- Checks cite sources. "bootstrap.sh needs >= 4.4" beats "bash seems old".
- Exit codes: `0` = runnable (warnings allowed), `1` = hard failures. CI depends on it.
- Transcripts stay honest. Mark analyst-verified rows (e.g. a WSL2 kernel string unit-tested on Linux) instead of letting them imply a machine ran them.

## Dev loop

```sh
./rattle-doctor              # environment checks
./rattle-doctor ~/rattle     # + repo checks
bash -n rattle-doctor        # syntax check
```

CI runs the doctor on `ubuntu-latest`, `windows-latest` and `macos-latest` runners on every push (`.github/workflows/doctor.yml`). The Windows job reproduces [anthropics/rattle#42](https://github.com/anthropics/rattle/issues/42)'s failed checkout and [#19](https://github.com/anthropics/rattle/issues/19)'s CRLF trap; the macOS job exercises the ARM64 row. If your change alters what a runner reports, update the transcript in `docs/first-run.md` in the same PR.

## Good first issues

- [ ] WSL2-specific check: read `.wslconfig` memory vs available RAM (the doctor hints at it but never reads it)
- [ ] Detect ARM64 Windows (Snapdragon X) and warn about qemu emulation explicitly
- [ ] Bazel cache-sharing check (README: "do not share AnTT's or Bazel's cache with people or jobs that you do not trust")
- [ ] Translate docs/setup.md to Chinese
