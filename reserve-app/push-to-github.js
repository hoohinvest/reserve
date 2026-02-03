#!/usr/bin/env node
/**
 * Push reserve-app to GitHub via REST API
 * Usage: node push-to-github.js [GITHUB_TOKEN]
 * Or: set GITHUB_TOKEN=your_token && node push-to-github.js
 */

import { readdir, readFile } from 'fs/promises';
import { join, relative } from 'path';
import { fileURLToPath } from 'url';
import { dirname } from 'path';

const __dirname = dirname(fileURLToPath(import.meta.url));
const REPO_OWNER = 'hoohinvest';
const REPO_NAME = 'reserve';
const BRANCH = 'main';
const SOURCE_DIR = __dirname;

const IGNORE = new Set(['node_modules', 'dist', '.git']);

async function getAllFiles(dir, base = '') {
  const files = [];
  const entries = await readdir(join(dir, base), { withFileTypes: true });
  for (const e of entries) {
    const rel = base ? `${base}/${e.name}` : e.name;
    if (IGNORE.has(e.name)) continue;
    if (e.isDirectory()) {
      files.push(...(await getAllFiles(dir, rel)));
    } else {
      files.push(rel);
    }
  }
  return files;
}

async function getFileSha(token, path) {
  try {
    const res = await fetch(
      `https://api.github.com/repos/${REPO_OWNER}/${REPO_NAME}/contents/${path}?ref=${BRANCH}`,
      {
        headers: {
          Accept: 'application/vnd.github.v3+json',
          Authorization: `Bearer ${token}`,
        },
      }
    );
    if (res.ok) {
      const data = await res.json();
      return data.sha;
    }
  } catch (_) {}
  return null;
}

async function createOrUpdateFile(token, path, content, sha) {
  const body = {
    message: sha ? `Update ${path}` : `Add reserve app: ${path}`,
    content: Buffer.from(content).toString('base64'),
    branch: BRANCH,
  };
  if (sha) body.sha = sha;

  const res = await fetch(
    `https://api.github.com/repos/${REPO_OWNER}/${REPO_NAME}/contents/${path}`,
    {
      method: 'PUT',
      headers: {
        Accept: 'application/vnd.github.v3+json',
        Authorization: `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(body),
    }
  );

  if (!res.ok) {
    const err = await res.text();
    throw new Error(`GitHub API error (${path}): ${res.status} ${err}`);
  }
  return res.json();
}

async function main() {
  const token = process.argv[2] || process.env.GITHUB_TOKEN;
  if (!token) {
    console.error('Usage: node push-to-github.js <GITHUB_TOKEN>');
    console.error('   Or: set GITHUB_TOKEN=your_token');
    console.error('\nCreate a token at: https://github.com/settings/tokens');
    console.error('Required scope: repo (Full control of private repositories)');
    process.exit(1);
  }

  const files = await getAllFiles(SOURCE_DIR);
  console.log(`Pushing ${files.length} files to ${REPO_OWNER}/${REPO_NAME}...`);

  for (const path of files) {
    const fullPath = join(SOURCE_DIR, path);
    const content = await readFile(fullPath);
    const sha = await getFileSha(token, path);
    await createOrUpdateFile(token, path, content, sha);
    console.log(`  ✓ ${path}`);
  }

  console.log(`\nDone! https://github.com/${REPO_OWNER}/${REPO_NAME}`);
}

main().catch((err) => {
  console.error(err.message);
  process.exit(1);
});
