// Read-only preparation: prints candidates, never promotes project state.
import fs from "node:fs";
import path from "node:path";
import { execFileSync } from "node:child_process";
import { pathToFileURL } from "node:url";
import { canonicalJson, canonicalJsonDigest, sha256Digest } from "../../src/content-digest.mjs";
import { validateRequirementsArtifact } from "../../src/requirements-artifact-validator.mjs";
import { validateArchitectureArtifact } from "../../src/architecture-artifact-validator.mjs";
import { architectureRuntimeArtifactContracts } from "../../src/architecture-runtime-contracts.mjs";
import { createModuleRegistry } from "../../src/module-registry.mjs";

const root = process.cwd();
const directory = "dogfood/runtime-reconciliation-20260918";
const git = (...args) => execFileSync("git", args, { cwd: root, encoding: "utf8", maxBuffer: 32 * 1024 * 1024 });
const revision = git("rev-parse", "HEAD").trim();
const includedPaths = ["src/", "contracts/", "examples/", "plugins/", "test/", "bin/", "project/", "package.json", "package-lock.json", "AGENTS.md"];

function inventory() {
  const names = [...new Set(git("ls-files", "--cached", "--others", "--exclude-standard", "-z", "--", ...includedPaths).split("\0").filter(Boolean))].sort();
  return names.map(name => {
    const filename = path.join(root, name);
    if (!fs.existsSync(filename)) return { path: name, status: "deleted" };
    if (!fs.lstatSync(filename).isFile()) throw new Error(`Non-regular source cannot be snapshotted: ${name}`);
    return { path: name, digest: sha256Digest(fs.readFileSync(filename)) };
  });
}

const files = inventory();
const treeDigest = canonicalJsonDigest(files);
const snapshot = {
  apiVersion: "devrelay.dev/v1alpha1", kind: "RepositorySnapshot",
  repository: root.replaceAll("\\", "/"), revision, treeDigest,
  includedPaths,
  excludedPaths: [".git/", "node_modules/", ".devrelay/", "docs/", "dogfood/", "ignored untracked files", "paths outside includedPaths"],
};
validateRequirementsArtifact(snapshot);

const inputs = new Map();
function bindFile(filename, id, type) {
  const bytes = fs.readFileSync(filename);
  const value = JSON.parse(bytes);
  const ref = { artifactId: id(value), schema: `https://devrelay.dev/artifacts/${type}/v1`,
    mediaType: `application/vnd.devrelay.${type}+json`, digest: sha256Digest(bytes), uri: pathToFileURL(path.resolve(filename)).href };
  inputs.set(ref.digest, bytes);
  return { value, ref };
}
function bindCandidate(value, id, type) {
  const bytes = Buffer.from(canonicalJson(value));
  const ref = { artifactId: id, schema: `https://devrelay.dev/artifacts/${type}/v1`,
    mediaType: `application/vnd.devrelay.${type}+json`, digest: sha256Digest(bytes), uri: `artifact://runtime-reconciliation/${id}` };
  inputs.set(ref.digest, bytes);
  return { value, ref };
}

const requirements = bindFile("project/requirements-baseline.json", v => v.baselineId, "requirements-baseline");
const overview = bindFile("project/project-overview-baseline.json", v => v.baselineId, "project-overview-baseline");
const architecture = bindFile("project/architecture-baseline.json", v => v.baselineId, "architecture-baseline");
const context = bindFile(`${directory}/project-context.json`, () => "project-context-runtime-reconciliation-20260918", "project-context");
validateRequirementsArtifact(requirements.value);
validateRequirementsArtifact(context.value);
validateArchitectureArtifact(architecture.value);
if (overview.value.requirementsBaseline.digest !== requirements.ref.digest) throw new Error("Approved project pair drift");
const repository = bindCandidate(snapshot, `repository-runtime-${treeDigest.slice(7, 23)}`, "repository-snapshot");
const state = bindCandidate({
  apiVersion: "devrelay.dev/v1alpha1", kind: "ProjectArchitectureState",
  stateId: "architecture-state-runtime-reconciliation-20260918", state: "baselined", projectLifecycle: "existing",
  projectContext: context.ref, requirementsBaseline: requirements.ref, projectOverviewBaseline: overview.ref,
  repositorySnapshot: repository.ref, architectureBaseline: architecture.ref,
}, "architecture-state-runtime-reconciliation-20260918", "project-architecture-state");
validateArchitectureArtifact(state.value);
const registry = createModuleRegistry({
  modules: [JSON.parse(fs.readFileSync("examples/modules/architecture-design.module.json"))],
  artifactContracts: architectureRuntimeArtifactContracts(),
});
const route = await registry.selectOperation({ id: "architecture-design", version: "0.1.0" }, state.ref,
  { artifacts: { load: ref => {
    const bytes = inputs.get(ref.digest);
    if (!bytes || sha256Digest(bytes) !== ref.digest) throw new Error("Unresolved exact input");
    return bytes;
  } } });
if (canonicalJsonDigest(inventory()) !== treeDigest || git("rev-parse", "HEAD").trim() !== revision) throw new Error("Repository changed during capture");
console.log(JSON.stringify({ authority: "candidate-inputs-only", inventoryAlgorithm: "canonical SHA-256 of sorted path/raw-byte-digest or deletion records", fileCount: files.length,
  requirements: requirements.ref, overview: overview.ref, architecture: architecture.ref, context: context.ref,
  repository, state, route }, null, 2));
