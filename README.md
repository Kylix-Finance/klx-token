<p align="center">
  <img src="assets/klx.png" width="104" height="104" alt="Kylix mint-green ring">
</p>

<h1 align="center">Kylix · KLX</h1>

<p align="center">
  <strong>Polkadot Hub mainnet &nbsp; · &nbsp; ERC-20 &nbsp; · &nbsp; 18 decimals</strong>
</p>

<p align="center">
  <a href="#add-klx-to-your-wallet">Wallet setup</a> &nbsp; · &nbsp;
  <a href="#what-holders-can-expect">Token rules</a> &nbsp; · &nbsp;
  <a href="#official-klx-icons">Official icons</a> &nbsp; · &nbsp;
  <a href="KlxToken.sol">Contract source</a>
</p>

**KLX is a standard OpenZeppelin ERC-20 token with minimal customization.**
Kylix issued **1 billion KLX** on 28 November 2026. No one can create more.
Holders can permanently destroy their own tokens, so the supply can fall.

## Add KLX to your wallet

1. Select **Polkadot Hub mainnet** in a compatible wallet.
2. If KLX is missing, choose **Import token** or **Add custom token**.
3. Paste this contract address and check the details below.

```text
0xd9879d6eeC1b6aA7a553D00907B43bEd921dC6b3
```

| Network | Chain ID | Token name | Symbol | Decimals |
| --- | --- | --- | --- | --- |
| Polkadot Hub mainnet | `420420419` | Kylix | **KLX** | 18 |

> [!IMPORTANT]
> Anyone can copy a token’s name and icon. Check the network and the full
> address. **Use the address above only to identify KLX.** To send tokens
> to someone, use their wallet’s receiving address.

## What holders can expect

| Question | How KLX works |
| --- | --- |
| **Can anyone mint more?** | No. All 1,000,000,000 KLX were created at launch. |
| **Who controls the contract?** | There is no owner, administrator or upgrade mechanism. |
| **Can transfers be blocked?** | The token has no account blacklist or pause switch. |
| **What does a transfer cost?** | Send 10 KLX to another wallet and it receives 10 KLX. The network can charge a separate transaction fee. |
| **What happens if I burn KLX?** | Burning 5 KLX permanently reduces your balance and the total supply by 5 KLX. You can only burn your own tokens. |
| **Does holding KLX earn interest?** | No. Lending, borrowing and staking are separate from this contract. |

### What does an approval do?

An approval gives another address permission to spend up to a limit you choose.
For example, if you approve **25 KLX** for an app, the approval moves no tokens.
The app can then transfer up to 25 KLX from your wallet.

KLX also supports [signed approvals (ERC-2612)](https://eips.ethereum.org/EIPS/eip-2612).
A compatible app can submit your signature to set that limit.
**Check who can spend your KLX and how much before you sign**, even if your
wallet shows no network fee.

## Official KLX icons

<img src="assets/klx-48.png" alt="KLX wallet icon" width="48" height="48" align="left">

This repository maintains the original artwork. The
[Kylix token list](https://www.kylix.finance/tokens/kylix.tokenlist.json)
pairs the Hub contract with the 256 px wallet icon.

| Use | Format | File in this repository | Direct link |
| --- | --- | --- | --- |
| Wallets and apps | PNG · 256 × 256 | [klx.png](assets/klx.png) | [Wallet PNG](https://www.kylix.finance/tokens/klx.png) |
| Block explorers | PNG · 48 × 48 | [klx-48.png](assets/klx-48.png) | [Explorer PNG](https://www.kylix.finance/tokens/klx-48.png) |
| Scalable artwork | SVG · vector | [klx.svg](assets/klx.svg) | [Original SVG](https://raw.githubusercontent.com/Kylix-Finance/klx-token/main/assets/klx.svg) |

For a wallet integration, use the hosted PNG links above. The Kylix website
builds from a [pinned copy of these icons](https://github.com/Kylix-Finance/klx-token/tree/d73bf0bf0d6895591ee6ae77d60a199d13ffdf75/assets),
so existing links keep working when the repository changes.

## Inside the contract

[ERC-20](https://eips.ethereum.org/EIPS/eip-20) gives wallets and apps a common
way to read balances, transfer tokens and request spending approvals.
KLX uses [OpenZeppelin’s implementation](https://docs.openzeppelin.com/contracts/5.x/api/token/erc20)
and its `ERC20Permit` extension. Each wallet decides which tokens it lists automatically.

The [30-line Kylix source file](KlxToken.sol) sets the name and symbol,
validates the initial recipients, issues the supply and lets holders burn KLX.

<details>
<summary><strong>Deployment record and reproducible build</strong></summary>

| Build and deployment | Value |
| --- | --- |
| OpenZeppelin Contracts | 5.7.0 |
| Solidity compiler | 0.8.38 |
| Deployment block | 23,694,963 |
| Deployment transaction | `0xede15b0a0381185eea18b6326c9264bad490f2ca92496462f0498cb5d5140369` |

### Reproduce the creation bytecode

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

</details>

---

The contract source is public for inspection and retains its `UNLICENSED`
designation. No human audited this publication.
