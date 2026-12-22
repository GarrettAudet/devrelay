import { execFileSync } from 'node:child_process';
import { cpSync, existsSync, mkdirSync, mkdtempSync, renameSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import assert from 'node:assert/strict';

const studio = fileURLToPath(new URL('../', import.meta.url));
const lockPath = join(studio, 'integration/specialists.lock.json');
// Upstream test fixtures can exceed the default Windows Git checkout path limit.
const git = (...args) => execFileSync('git', ['-c', 'core.longpaths=true', ...args], { encoding: 'utf8' }).trim();

function validateEntry(entry) {
  assert.match(entry.commit, /^[0-9a-f]{40}$/);
  assert.match(entry.source, /^https:\/\/github\.com\/[\w.-]+\/[\w.-]+\.git$/);
  assert(Array.isArray(entry.files) && entry.files.length, 'Expected specialist entry points');
}

export function verifySpecialist(entry, root = studio) {
  validateEntry(entry);
  const folder = join(root, '.tools', 'specialists', entry.commit);
  assert(existsSync(join(folder, '.git')), 'Specialist is missing. Run restore.');
  const run = (...args) => git('-C', folder, ...args);
  assert.equal(run('rev-parse', 'HEAD'), entry.commit, 'Wrong specialist revision');
  assert.equal(run('remote', 'get-url', 'origin'), entry.source, 'Wrong specialist origin');
  assert.equal(run('status', '--porcelain', '--untracked-files=all', '--ignored'), '', 'Modified specialist');
  for (const path of entry.files) {
    assert.match(path, /^[\w.-]+(?:\/[\w.-]+)*$/);
    assert(!path.split('/').includes('..'));
    run('ls-files', '--error-unmatch', path);
  }
  return folder;
}

export function verifyLibrary(root = studio) {
  const entries = JSON.parse(readFileSync(join(root, 'integration/specialists.lock.json')));
  assert(Object.keys(entries).length, 'Empty specialist lock');
  for (const entry of Object.values(entries)) verifySpecialist(entry, root);
  return entries;
}

function restore(entry) {
  const parent = join(studio, '.tools', 'specialists');
  mkdirSync(parent, { recursive: true });
  validateEntry(entry);
  const folder = join(parent, entry.commit);
  if (!existsSync(folder)) {
    const temp = mkdtempSync(join(parent, 'fetch-'));
    git('init', '-q', temp);
    git('-C', temp, 'remote', 'add', 'origin', entry.source);
    git('-C', temp, 'fetch', '--depth=1', 'origin', entry.commit);
    git('-C', temp, '-c', 'core.autocrlf=false', 'checkout', '-q', '--detach', entry.commit);
    renameSync(temp, folder);
  }
  verifySpecialist(entry);
}

// Materialize only the selected planning skill and its support folders.
// The caller supplies a new directory outside the application and grading workspaces.
export function exportSkill(name, destination, root = studio) {
  const entries = verifyLibrary(root);
  assert(Object.hasOwn(entries, name), 'Unknown planning skill');
  const entry = entries[name];
  const source = join(root, '.tools', 'specialists', entry.commit);
  const folders = new Set();
  for (const file of entry.files) {
    const match = /^skills\/([a-z0-9-]+)\//.exec(file);
    assert(match, 'Not a skill directory');
    folders.add(match[1]);
  }
  mkdirSync(destination);
  for (const folder of folders) {
    cpSync(join(source, 'skills', folder), join(destination, '.agents', 'skills', folder), { recursive: true });
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const [action, proposals] = process.argv.slice(2);
  if (action === 'export') {
    exportSkill(proposals, process.argv[4]);
  } else if (action === 'verify') {
    console.log(Object.keys(verifyLibrary()));
  } else {
    assert(['restore', 'stage'].includes(action), 'Use restore, verify, export <name> <new-dir> or stage <proposed-lock.json>');
    const entries = JSON.parse(readFileSync(action === 'stage' ? resolve(proposals) : lockPath));
    if (action === 'stage') {
      const current = JSON.parse(readFileSync(lockPath));
      assert.deepEqual(Object.keys(entries).sort(), Object.keys(current).sort());
      for (const [key, entry] of Object.entries(entries)) assert.equal(entry.source, current[key].source);
    }
    for (const entry of Object.values(entries)) restore(entry);
    if (action === 'stage') {
      writeFileSync(lockPath + '.candidate', JSON.stringify(entries, null, 2) + '\n', { flag: 'wx' });
    }
  }
}
