# Kylix (KLX) on Polkadot Hub

**KLX is a standard OpenZeppelin ERC-20 token with minimal customization.**
Kylix issued one billion KLX at launch. No one can create more. Holders can
permanently destroy some of their own tokens, so the total supply can fall.

## How to identify KLX

If your wallet supports Polkadot Hub and asks you to add a custom token,
select **Polkadot Hub mainnet** and check the full contract address.
Other tokens can use the same name and symbol.

| Wallet field | Value |
| --- | --- |
| Token name | Kylix |
| Symbol | KLX |
| Network | Polkadot Hub mainnet (chain ID `420420419`) |
| Contract address | `0xd9879d6eeC1b6aA7a553D00907B43bEd921dC6b3` |
| Decimals | 18 |

Use this address to identify KLX in a wallet. **Do not send tokens to the
contract address.** To pay someone, use their receiving address.

## KLX icons

![KLX icon](assets/klx-48.png)

The [Kylix token list](https://www.kylix.finance/tokens/kylix.tokenlist.json)
links the Polkadot Hub contract above to the wallet icon. The icon alone
cannot identify a token. Check the network and contract address too.

| Format | Download | Hosted URL |
| --- | --- | --- |
| Wallet PNG (256 × 256) | [klx.png](assets/klx.png) | [Wallet icon](https://www.kylix.finance/tokens/klx.png) |
| Explorer PNG (48 × 48) | [klx-48.png](assets/klx-48.png) | [Explorer icon](https://www.kylix.finance/tokens/klx-48.png) |
| Scalable vector | [klx.svg](assets/klx.svg) | [Vector icon](https://raw.githubusercontent.com/Kylix-Finance/klx-token/main/assets/klx.svg) |

## What the token allows

| Question | Answer |
| --- | --- |
| How many KLX were issued? | 1,000,000,000 KLX on 28 November 2026. |
| Can anyone mint more? | No. The code that creates tokens ran once, at launch. |
| Does anyone have special control? | No. There is no owner or administrator role. The founders have the same token permissions as other holders. |
| Can Kylix change the rules? | The contract has no upgrade mechanism. |
| Can Kylix freeze accounts or pause transfers? | No. The token has no blacklist or pause feature. |
| Does KLX charge a transfer fee? | No. If you send 10 KLX to another wallet, it receives 10 KLX. The network can charge a separate transaction fee. |
| Can I burn KLX? | Yes. Burning permanently removes KLX from your own balance and the total supply. You cannot burn another holder’s tokens. |
| Does holding KLX start a loan or earn interest? | No. Lending, borrowing and staking are separate from this token contract. |

## How KLX works with wallets and apps

[ERC-20](https://eips.ethereum.org/EIPS/eip-20) gives wallets and apps a common
way to check balances, transfer tokens and request permission to spend them.
KLX uses [OpenZeppelin’s implementation](https://docs.openzeppelin.com/contracts/5.x/api/token/erc20).
A wallet can support ERC-20 on Polkadot Hub without automatically listing KLX.

An **approval** lets another address, such as an app’s contract, spend up to
an amount you choose. For example, approving 25 KLX lets that address transfer
up to 25 KLX from your wallet. The approval itself moves no tokens.

KLX also supports **signed approvals** through [ERC-2612](https://eips.ethereum.org/EIPS/eip-2612)
(`ERC20Permit`). A compatible app can submit your signature to set the spending
limit. **Check the spender and amount before signing**, even when your wallet
shows no network fee.

## What Kylix customized

[KlxToken.sol](KlxToken.sol) contains 30 lines, including comments and blank
lines. It sets the token name and symbol, checks the two recipient addresses,
splits the initial supply equally and lets holders burn their own KLX.
OpenZeppelin supplies the standard balance, transfer and approval logic.

## Technical verification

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

The source retains its UNLICENSED designation. No human audited this publication.
