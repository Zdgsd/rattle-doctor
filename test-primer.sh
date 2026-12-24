#!/usr/bin/env bash
set -euo pipefail

doctor="$(cd "$(dirname "$0")" && pwd)/rattle-doctor"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q "test repo"
mkdir -p "test repo/antt/target/release" "test repo/antt/docs/primer/src"
touch "test repo/antt/docs/primer/src/Toy.antt"
cat > "test repo/antt/target/release/antt" <<'EOF'
#!/usr/bin/env bash
[[ $1 == check && $2 == --allow-holes && $3 == */Toy.antt && -f $3 ]]
EOF
chmod +x "test repo/antt/target/release/antt"

for repo in "test repo" "$tmp/test repo"; do
  # Unrelated environment checks can fail on a machine without the toolchain.
  bash "$doctor" "$repo" > output || [ "$?" -eq 1 ]
  grep -F 'first-run smoke: antt checked Toy.antt, exit 0' output || {
    cat output
    exit 1
  }
done
