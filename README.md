# Kylix (KLX) on Polkadot Hub

[KlxToken.sol](KlxToken.sol) is the token contract for chain ID 420420419.
The [deployment transaction](https://blockscout.polkadot.io/tx/0xede15b0a0381185eea18b6326c9264bad490f2ca92496462f0498cb5d5140369)
created [0xd9879d6eeC1b6aA7a553D00907B43bEd921dC6b3](https://blockscout.polkadot.io/address/0xd9879d6eeC1b6aA7a553D00907B43bEd921dC6b3).

The constructor issues 1,000,000,000 KLX with 18 decimals and splits them equally
between two recipients. Holders can burn their own tokens, reducing total supply.
The contract exposes no mint function after construction.

## Reproduce the creation bytecode

Run from the repository root with Bash, native solc 0.8.38+commit.1835d247,
npm, jq, xxd and sha256sum. The build uses OpenZeppelin Contracts 5.7.0.

```bash
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
npm install --prefix "$work" --ignore-scripts --no-audit --no-fund @openzeppelin/contracts@5.7.0
solc --base-path . --include-path "$work/node_modules" --evm-version cancun \
  --optimize --optimize-runs 200 --no-cbor-metadata --metadata-hash none \
  --combined-json bin,bin-runtime KlxToken.sol > "$work/build.json"
for field in bin bin-runtime; do
  jq -er --arg field "$field" '.contracts["KlxToken.sol:KlxToken"][$field]' "$work/build.json" |
    xxd -r -p > "$work/$field"
done
cd "$work"
sha256sum --check <<'HASHES'
678b05b3e211e7a0db1a07f3347c2ae440625481b6d873b0723b1f856d2a48ae  bin
dcfc31cf0ce48cd591d1c888b43d237d184fbacd2033be1ed037fa20954fc9af  bin-runtime
HASHES
```

Both checks should print `OK`. Compare the creation bytecode with the deployment
input after removing the last 64 bytes (the two ABI-encoded recipient addresses).
The second hash covers the compiler's runtime template, before the constructor
sets immutable values.

The source retains its UNLICENSED designation. No human audited this publication.
