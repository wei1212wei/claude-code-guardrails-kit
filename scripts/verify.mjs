import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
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

test('both PreToolUse bash hook scripts enforce exit code 2 and required checks', () => {
  const guardBash = fs.readFileSync(path.join(root, '.claude/hooks/guard-bash.sh'), 'utf8');
  const guardMain = fs.readFileSync(path.join(root, '.claude/hooks/guard-main-push.sh'), 'utf8');
  assert.ok(guardBash.includes('exit 2'));
  assert.ok(guardBash.includes('.env'));
  assert.ok(guardMain.includes('exit 2'));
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
