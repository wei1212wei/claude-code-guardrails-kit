import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

test('.claude/settings.json is valid JSON with hardened deny rules and PreToolUse Bash hooks', () => {
  const cfg = JSON.parse(fs.readFileSync(path.join(root, '.claude/settings.json'), 'utf8'));
  assert.ok(Array.isArray(cfg.permissions.deny));
  assert.ok(cfg.permissions.deny.includes('Read(.env)'));
  assert.ok(cfg.permissions.deny.includes('Bash(rm -rf:*)'));
  assert.ok(cfg.permissions.deny.includes('Bash(git push --force:*)'));
  const preBash = cfg.hooks.PreToolUse.find((g) => g.matcher === 'Bash');
  assert.ok(preBash && preBash.hooks.length >= 2);
});

test('both PreToolUse bash hook scripts enforce fail-closed JSON extraction and exit code 2', () => {
  const guardBash = fs.readFileSync(path.join(root, '.claude/hooks/guard-bash.sh'), 'utf8');
  const guardMain = fs.readFileSync(path.join(root, '.claude/hooks/guard-main-push.sh'), 'utf8');
  assert.ok(guardBash.includes('exit 2'));
  assert.ok(guardBash.includes('Fail-closed:'));
  assert.ok(guardBash.includes('.env'));
  assert.ok(guardMain.includes('exit 2'));
  assert.ok(guardMain.includes('Fail-closed:'));
  assert.ok(guardMain.includes('git rev-parse --abbrev-ref HEAD'));
});

test('AGENTS.md stays lean (<40 lines) and SKILL.md + Cursor .mdc include valid frontmatter', () => {
  const agents = fs.readFileSync(path.join(root, 'AGENTS.md'), 'utf8').trim().split(/\r?\n/);
  assert.ok(agents.length <= 40, `AGENTS.md is ${agents.length} lines (>40)`);

  const skill = fs.readFileSync(path.join(root, '.claude/skills/pr-security-reviewer/SKILL.md'), 'utf8');
  assert.ok(/^---\r?\n[\s\S]*?name:\s*pr-security-reviewer[\s\S]*?---/m.test(skill));

  const mdc = fs.readFileSync(path.join(root, '.cursor/rules/core-guardrails.mdc'), 'utf8');
  assert.ok(mdc.includes('alwaysApply: false'));
});

// End-to-end bash execution tests (runs automatically on Linux/macOS CI where bash is POSIX-native)
const hasPosixBash = process.platform !== 'win32' && spawnSync('bash', ['--version']).status === 0;

test('live bash execution: blocks git push origin main, rm -rf, and missing-parser fail-closed; allows feature branch push', { skip: !hasPosixBash }, () => {
  const bashBin = spawnSync('which', ['bash'], { encoding: 'utf8' }).stdout.trim() || '/bin/bash';
  const catBin = spawnSync('which', ['cat'], { encoding: 'utf8' }).stdout.trim() || '/bin/cat';
  const runHook = (relScript, cmdText, envOverride) => {
    const scriptPath = path.join(root, relScript);
    const payload = JSON.stringify({ tool_input: { command: cmdText } });
    return spawnSync(bashBin, [scriptPath], {
      input: payload,
      encoding: 'utf8',
      env: envOverride || process.env,
    });
  };

  // 1. Block direct push to main
  const mainRes = runHook('.claude/hooks/guard-main-push.sh', 'git push origin main');
  assert.equal(mainRes.status, 2, `Expected exit 2, got ${mainRes.status}: ${mainRes.stderr}`);

  // 2. Allow explicit push to feature branch (even if CI repo HEAD is main, use feature refspec)
  const featRes = runHook('.claude/hooks/guard-main-push.sh', 'git push origin feat/demo:feat/demo');
  assert.equal(featRes.status, 0, `Expected exit 0, got ${featRes.status}: ${featRes.stderr}`);

  // 3. Block rm -rf and cat .env
  assert.equal(runHook('.claude/hooks/guard-bash.sh', 'rm -rf ./tmp').status, 2);
  assert.equal(runHook('.claude/hooks/guard-bash.sh', 'cat .env').status, 2);
  assert.equal(runHook('.claude/hooks/guard-bash.sh', 'npm test').status, 0);

  // 4. Fail-closed when PATH contains no jq, node, or python3 (only cat)
  const noParserDir = fs.mkdtempSync(path.join(os.tmpdir(), 'ccgk-noparser-'));
  try {
    fs.symlinkSync(catBin, path.join(noParserDir, 'cat'));
    const noParserRes = runHook('.claude/hooks/guard-main-push.sh', 'git push origin main', { PATH: noParserDir });
    assert.equal(noParserRes.status, 2, `Expected fail-closed exit 2 without JSON parsers, got ${noParserRes.status}: ${noParserRes.stderr}`);
  } finally {
    fs.rmSync(noParserDir, { recursive: true, force: true });
  }
});
