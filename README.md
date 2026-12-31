<p align="center">
  <img src="assets/klx.png" width="104" height="104" alt="Kylix mint-green ring">
</p>

<h1 align="center">Kylix · KLX</h1>

<p align="center">
  <strong>Polkadot Hub mainnet &nbsp; · &nbsp; ERC-20 &nbsp; · &nbsp; 18 decimals</strong>
</p>

<p align="center">
  <a href="https://www.kylix.finance/">Kylix website</a> &nbsp; · &nbsp;
  <a href="#add-klx-to-your-wallet">Wallet setup</a> &nbsp; · &nbsp;
  <a href="#what-holders-can-expect">Token rules</a> &nbsp; · &nbsp;
  <a href="#official-klx-icons">Official icons</a> &nbsp; · &nbsp;
  <a href="#integration-and-verification">Developer resources</a> &nbsp; · &nbsp;
  <a href="#security-and-transparency">Security</a> &nbsp; · &nbsp;
  <a href="SECURITY.md">Report a concern</a>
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

## Integration and verification

| I want to… | Start here |
| --- | --- |
| Add KLX to a wallet or exchange | [Token metadata](kylix.tokenlist.json) · [Live token list](https://www.kylix.finance/tokens/kylix.tokenlist.json) · [Icons](#official-klx-icons) |
| Connect an app to KLX | [Contract ABI](KlxToken.abi.json) lists the functions, events and errors an app can use. |
| Inspect the token rules | [Solidity source](KlxToken.sol) · [Automated tests](test/KlxToken.t.sol) |
| Check what was deployed | [Hub deployment record](deployment.json) includes the contract address, block, transaction and SHA-256 hashes. |
| Reproduce the build | [Build script](scripts/build.mjs) · [Local test runner](scripts/test.sh) · [Read-only Hub check](scripts/check-hub.mjs) |
| Report a security concern | [Private reporting instructions](SECURITY.md) |

### Inside the contract

[ERC-20](https://eips.ethereum.org/EIPS/eip-20) gives wallets and apps a common
way to read balances, transfer tokens and request spending approvals.
KLX uses [OpenZeppelin’s implementation](https://docs.openzeppelin.com/contracts/5.x/api/token/erc20)
and its `ERC20Permit` extension. Each wallet decides which tokens it lists automatically.

The [30-line Kylix source file](KlxToken.sol) sets the name and symbol,
validates the initial recipients, issues the supply and lets holders burn KLX.

### Verify KLX yourself

The checks run from a clone of this repository. You do not need a wallet,
a funded account or a private key.

<details>
<summary><strong>1 · Rebuild the contract and check the published files</strong></summary>

Use Node.js 22, npm and native [Solidity 0.8.38](https://github.com/argotorg/solidity/releases/tag/v0.8.38)
(`0.8.38+commit.1835d247`). Put `solc` on your PATH. On x86-64 Linux, run
these commands from the repository root to download it, check its hash and
use it in the current terminal.

```sh
mkdir -p build/bin &&
curl -fL -o build/bin/solc https://github.com/argotorg/solidity/releases/download/v0.8.38/solc-static-linux &&
echo "65c3180a336eabb6bdc4bbd49cc405aeb233976964ae6c11fba2a6c8be8f3243  build/bin/solc" | sha256sum -c &&
chmod +x build/bin/solc &&
export PATH="$PWD/build/bin:$PATH"
```

Then, from the repository root, run

```sh
npm ci --ignore-scripts
npm run build
```

Installation retrieves the locked OpenZeppelin Contracts 5.7.0 package.
The build runs locally and compares the token metadata, source, ABI, creation
bytecode and runtime template with the published files. Look for `OK`.
The compiled artifact is written to `build/KlxToken.json`.

The compiler targets Cancun with 200 optimizer runs, via IR disabled and
no appended CBOR metadata. The [deployment record](deployment.json) lists
the expected hashes. The runtime template is the compiled code before
the constructor fills in values such as the contract address and chain ID.

</details>

<details>
<summary><strong>2 · Run the token tests offline</strong></summary>

After installation, use Bash and [Foundry](https://getfoundry.sh/) with
`forge` and `solc` on your PATH.

```sh
npm test
```

This repeats the build checks and runs six local tests covering the token
identity, initial supply, recipient checks, transfers, burning, spending
limits and signed approvals. The transfer and burn test tries 256 amounts.
All test accounts and signatures are local fixtures.

</details>

<details>
<summary><strong>3 · Compare the build with Polkadot Hub mainnet</strong></summary>

After installation, run the optional online check.

```sh
npm run verify:hub
```

The script makes read-only requests to `https://eth-rpc.polkadot.io/`.
It checks chain ID `420420419`, the creation transaction and its successful
receipt at block **23,694,963**. It compares the compiled creation code
with the transaction input, excluding the two constructor arguments.

The script also checks the full deployed code against the recorded hash
at a finalized block. It then clears only the immutable fields identified
by the compiler and compares the result with the runtime template.
A successful run prints `OK` and the finalized block number.
This local comparison does not publish source code to a block explorer.

</details>

## Security and transparency

| What would you like to check? | Where to look |
| --- | --- |
| Can anyone create more KLX or spend my tokens? | Read the [token rules](#what-holders-can-expect) or [verify the deployed contract](#verify-klx-yourself). |
| What could happen to my money if I deposit or borrow? | Explore the [Kylix lending risk checks](https://github.com/Kylix-Finance/kylix-security-checks) and the examples you can repeat. |
| Which checks passed and what remains untested? | Read the [published security reports](https://github.com/Kylix-Finance/kylix-security-checks/releases) and their limits. |

Kylix designs and runs the lending checks. They cover the lending app and
do not provide an independent audit of KLX or a guarantee against loss.

For a suspected security problem, [report it privately](SECURITY.md).
For general information, visit [www.kylix.finance](https://www.kylix.finance/).

The contract source is public for inspection and retains its `UNLICENSED`
designation. No human audited this publication.
