import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { createHash } from "node:crypto";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";

const json = path => JSON.parse(readFileSync(path, "utf8"));
const record = json("deployment.json");
const list = json("kylix.tokenlist.json");
assert.deepEqual(list.tokens, [{
  chainId: record.chainId, address: record.address, name: "Kylix", symbol: "KLX",
  decimals: 18, logoURI: "https://www.kylix.finance/tokens/klx.png"
}]);
assert.equal(json("node_modules/@openzeppelin/contracts/package.json").version, record.openzeppelin);
let solcVersion;
try {
  solcVersion = execFileSync("solc", ["--version"], { encoding: "utf8" });
} catch (error) {
  if (error.code !== "ENOENT") throw error;
  console.error(`solc was not found on your PATH. Install Solidity ${record.compiler} (see README.md).`);
  process.exit(1);
}
assert.ok(solcVersion.includes("Version: " + record.compiler + "."),
  `Expected solc ${record.compiler}, found:\n${solcVersion}`);

const source = readFileSync("KlxToken.sol", "utf8");
const input = {
  language: "Solidity",
  sources: { "KlxToken.sol": { content: source } },
  settings: {
    evmVersion: record.evmVersion,
    optimizer: { enabled: true, runs: record.optimizerRuns },
    viaIR: false,
    metadata: { appendCBOR: false, bytecodeHash: "none" },
    outputSelection: { "KlxToken.sol": { KlxToken: [
      "abi", "evm.bytecode.object", "evm.deployedBytecode.object",
      "evm.deployedBytecode.immutableReferences"
    ] } }
  }
};
const output = JSON.parse(execFileSync("solc", [
  "--standard-json", "--base-path", ".", "--include-path", "node_modules"
], { input: JSON.stringify(input), encoding: "utf8" }));
for (const diagnostic of output.errors ?? []) {
  if (diagnostic.severity === "error") throw new Error(diagnostic.formattedMessage);
}
const { abi, evm } = output.contracts["KlxToken.sol"].KlxToken;
assert.deepEqual(abi, json("KlxToken.abi.json"), "Published ABI differs from solc");
const creation = Buffer.from(evm.bytecode.object, "hex");
const runtimeTemplate = Buffer.from(evm.deployedBytecode.object, "hex");
for (const [name, bytes] of Object.entries({ source, creation, runtimeTemplate })) {
  assert.equal(createHash("sha256").update(bytes).digest("hex"), record.sha256[name], name);
}
mkdirSync("build", { recursive: true });
writeFileSync("build/KlxToken.json", JSON.stringify({ abi, evm }, null, 2) + "\n");
console.log("OK: token list, source, ABI, creation bytecode and runtime template");
