// Generate exact candidate evidence. Existing unequal files are never overwritten.
import fs from "node:fs";
import { canonicalJson, sha256Digest } from "../../src/content-digest.mjs";
import { buildArchitectureCandidate, validateCandidateStructure } from "./architecture-candidate.mjs";
import { renderWorkspace } from "./render-workspace.mjs";

const directory = "dogfood/runtime-reconciliation-20260918";
const validation = validateCandidateStructure();
const candidate = buildArchitectureCandidate();
const workspace = renderWorkspace(candidate.sections.architectureModel.content, candidate.sections.diagrams.content.views);
const outputs = [[`${directory}/workspace.dsl`, Buffer.from(workspace)],
  [`${directory}/architecture-change-set-draft.json`, Buffer.from(canonicalJson(candidate))]];
for (const [filename, bytes] of outputs) {
  if (fs.existsSync(filename) && !fs.readFileSync(filename).equals(bytes)) throw new Error(`Existing candidate differs: ${filename}`);
}
for (const [filename, bytes] of outputs) {
  if (!fs.existsSync(filename)) fs.writeFileSync(filename, bytes, { flag: "wx" });
}
console.log(JSON.stringify({ validation, outputs: outputs.map(([path, bytes]) => ({ path, digest: sha256Digest(bytes) })) }));
