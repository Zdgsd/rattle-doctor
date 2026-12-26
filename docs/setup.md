# Setup guide

From a bare Windows machine to a running Rattle compiler. Run `rattle-doctor` after each numbered section — it tells you when you're done.

## 0. Prerequisites

- Windows 10 2004+ / Windows 11, **or** any x86-64 Linux
- ~100 GB free disk (tests want it; bootstrap adds more)
- 32 GiB RAM strongly recommended for the first bootstrap (the README benchmarks on 12 cores / 32 GiB)
- Patience: the full bootstrap takes 4–6 hours

## 1. Get WSL2 (Windows only)

```powershell
wsl --install          # Ubuntu by default
wsl --update
```

If your box has under 32 GiB, cap WSL's memory in `%USERPROFILE%\.wslconfig`:

```ini
[wsl2]
memory=24GB
```

## 2. Toolchain (inside WSL)

```sh
# Rust — bootstrap stage 0 (AnTT) is built with Cargo, targeting musl
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Bazel — the repo pins 9.3.1 via .bazelversion; bazelisk honours that automatically
npm i -g @bazel/bazelisk
#   or: go install github.com/bazelbuild/bazelisk@latest

# Lean — optional, only needed for x86-model/
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh

rattle-doctor    # every row should be ✓ before you continue
```

## 3. Clone — on ext4, not /mnt/c

```sh
git clone https://github.com/anthropics/rattle ~/rattle
```

Then add the musl target **from inside `antt/`**:

```sh
cd ~/rattle/antt && rustup target add x86_64-unknown-linux-musl
```

The repo pins a toolchain in `antt/rust-toolchain.toml`, and `rustup target add` installs into whichever toolchain is active where you run it. From the home dir you'd add it to the default toolchain, the pinned one would still lack it, and bootstrap stage 0 would die with `can't find crate for std`. This is the README's own instruction (`cd ../antt && rustup target add ...`); the rig learned it the hard way.

Why ext4: the 9p filesystem under `/mnt/c` is slow for git and bazel, and Windows name rules leak into the checkout — `con.rs` (reserved `CON`), `pushout_iso*.antt` (`*`), symlinks ([issue #42](https://github.com/anthropics/rattle/issues/42)). On ext4 all of it is moot. `rattle-doctor ~/rattle` verifies.

## 4. Bootstrap

```sh
cd ~/rattle/rattle
./bootstrap.sh
```

Six stages: AnTT via Cargo → a slow compiler without prover → the full compiler → a dev build → an O3 build → the last two rebuilt and compared byte for byte. 4–6 hours on 12 cores. **A healthy run can be silent for an hour** — [check which stage started](troubleshooting.md#bootstrap-looks-hung) before retrying. Result: `build/rattle`.

Fast path, once you have *any* compiler: `./bootstrap.sh build/rattle` (~45 min). That compiler is then trusted, and no stage has a theorem covering it.

## 5. First programs

The examples depend on the bootstrapped compiler (`build/rattle`), which is why section 4 comes first. Bazel says so explicitly: without it, `//:bootstrapped` fails with `missing input file '//:build/rattle'`.

```sh
bazel build //examples/exprc/cli
echo '1 2 add 7 mul neg' | bazel-bin/examples/exprc/cli/cli > program
chmod +x program && ./program    # prints -21 — a verified compiler, proved against the x86 model
```

Other examples: `chunks`, `zlib`, `ray_tracer`, `rounding` — each has its own BUILD.bazel; read its README. The dev loop is `bazel run //examples/exprc:exprc.dev`: it prints each open proof goal with the facts it may use. Run it after every edit, close one goal at a time, expect twenty runs or more. Never guess a name — copy it from the output.

## 6. Learn the language

- `rattle/docs/GUIDE.md` — read it once, ~5,000 tokens
- The repo ships **two Agent Skills** (`skills/rattle`, `skills/antt`) in Agent Skills format — copy them into your AI tool's skills folder; that's how agents write correct `.rt`/`.antt`
- `antt/docs/primer*.md` — the proof assistant's primer series

## Tests

```sh
bazel test --define checked=off //...               # ~90 min on 12 cores
bazel test //compiler:proved //compiler:verdicts    # the compiler's own proofs
```

Allow 32 GiB and 100 GB. Tests run *unverified* programs — run them in a sandbox.
