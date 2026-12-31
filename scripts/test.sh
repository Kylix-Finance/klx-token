#!/usr/bin/env bash
set -euo pipefail
command -v forge >/dev/null || {
  echo "forge was not found on your PATH. Install Foundry (see README.md)." >&2
  exit 1
}
# Use only this repository's source and tests in an isolated Foundry project.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/src" "$work/test" "$work/lib/@openzeppelin"
cp KlxToken.sol "$work/src/"
cp test/KlxToken.t.sol "$work/test/"
cp -R node_modules/@openzeppelin/contracts "$work/lib/@openzeppelin/"
cat > "$work/foundry.toml" <<'TOML'
[profile.default]
remappings = ["@openzeppelin/contracts/=lib/@openzeppelin/contracts/"]
auto_detect_remappings = false
evm_version = "cancun"
optimizer = true
optimizer_runs = 200
bytecode_hash = "none"
cbor_metadata = false
TOML
forge test --root "$work" --use "$(command -v solc)" --offline --fuzz-runs 256
