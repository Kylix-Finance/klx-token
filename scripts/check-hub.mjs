import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";

const record = JSON.parse(readFileSync("deployment.json", "utf8"));
const { evm } = JSON.parse(readFileSync("build/KlxToken.json", "utf8"));
async function read(method, ...params) {
  const response = await fetch("https://eth-rpc.polkadot.io/", {
    method: "POST", redirect: "error", signal: AbortSignal.timeout(20000),
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ jsonrpc: "2.0", id: 1, method, params })
  });
  assert.ok(response.ok, method + " HTTP " + response.status);
  const message = await response.json();
  assert.ok(message.id === 1 && !message.error && message.result != null,
    method + " failed: " + (message.error?.message ?? "missing result"));
  return message.result;
}

assert.equal(Number(await read("eth_chainId")), record.chainId);
const tx = await read("eth_getTransactionByHash", record.transactionHash);
const receipt = await read("eth_getTransactionReceipt", record.transactionHash);
assert.equal(tx.hash, record.transactionHash);
assert.equal(tx.to, null);
assert.equal(receipt.transactionHash, tx.hash);
assert.equal(receipt.status, "0x1");
assert.equal(receipt.contractAddress.toLowerCase(), record.address.toLowerCase());
assert.equal(tx.blockHash, record.blockHash);
assert.equal(receipt.blockHash, record.blockHash);
assert.equal(Number(receipt.blockNumber), record.blockNumber);
// The constructor takes two ABI-encoded addresses (two 32-byte words).
assert.match(tx.input.slice(-128), /^(0{24}[a-f0-9]{40}){2}$/i);
assert.equal(tx.input.slice(0, -128), "0x" + evm.bytecode.object);

const block = await read("eth_getBlockByNumber", "finalized", false);
assert.ok(Number(block.number) >= record.blockNumber);
const code = await read("eth_getCode", record.address, block.number);
assert.match(code, /^0x([0-9a-f]{2})+$/i);
const runtime = Buffer.from(code.slice(2), "hex");
assert.equal(createHash("sha256").update(runtime).digest("hex"), record.sha256.deployedRuntime);
// Compare the compiled template after clearing only the immutable slots reported by solc.
for (const { start, length } of Object.values(evm.deployedBytecode.immutableReferences).flat()) {
  runtime.fill(0, start, start + length);
}
assert.equal(runtime.toString("hex"), evm.deployedBytecode.object);
console.log("OK: Hub deployment, receipt and runtime at finalized block", Number(block.number));
