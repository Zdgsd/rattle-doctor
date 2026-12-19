#!/usr/bin/env bash
# install.sh — curl-and-go for the Rattle ecosystem.
#
#   curl -fsSL https://raw.githubusercontent.com/Zdgsd/rattle-doctor/main/install.sh | bash
#
# Installs into $BIN_DIR (default: ~/.local/bin, no sudo needed):
#   rattle-doctor  the readiness check (pure bash, any arch)
#   antt           the proof assistant, prebuilt static musl binary (x86_64)
#   rattle         the compiler — once the bootstrap lands and it ships
#
# Env: BIN_DIR  install location (default: $HOME/.local/bin)
set -euo pipefail

BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
BASE="https://github.com/Zdgsd/rattle-doctor/releases/download"
RAW="https://raw.githubusercontent.com/Zdgsd/rattle-doctor/main"

mkdir -p "$BIN_DIR"

# rattle-doctor: pure bash, works everywhere
curl -fsSL "$RAW/rattle-doctor" -o "$BIN_DIR/rattle-doctor"
chmod +x "$BIN_DIR/rattle-doctor"
echo "  rattle-doctor installed"

# antt: static musl binary, x86_64 only
if [ "$(uname -m)" = "x86_64" ]; then
  curl -fsSL "$BASE/antt-v0.0.0/antt" -o "$BIN_DIR/antt"
  curl -fsSL "$BASE/antt-v0.0.0/antt.sha256" -o "$BIN_DIR/antt.sha256"
  if (cd "$BIN_DIR" && sha256sum -c antt.sha256 >/dev/null 2>&1); then
    rm -f "$BIN_DIR/antt.sha256"
    chmod +x "$BIN_DIR/antt"
    if "$BIN_DIR/antt" --version >/dev/null 2>&1; then
      echo "  antt installed: $("$BIN_DIR/antt" --version 2>/dev/null | head -1)"
    else
      echo "  warning: antt installed but --version failed — check the download"
    fi
  else
    echo "  error: antt sha256 mismatch (corrupt download); not installed" >&2
    rm -f "$BIN_DIR/antt" "$BIN_DIR/antt.sha256"
    exit 1
  fi
else
  echo "  antt: skipped — the prebuilt binary is x86_64 (you are $(uname -m));"
  echo "        build from source, or watch for an arm64 release"
fi

# rattle compiler: ships when the bootstrap lands; skipped silently until then
if curl -fsSL "$BASE/rattle-v0.0.0/rattle" -o "$BIN_DIR/rattle" 2>/dev/null; then
  chmod +x "$BIN_DIR/rattle"
  echo "  rattle installed"
fi

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "  note: $BIN_DIR is not on your PATH" ;;
esac
echo "done."
