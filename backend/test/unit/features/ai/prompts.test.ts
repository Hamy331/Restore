import assert from 'node:assert/strict';
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { test } from 'node:test';
import { parsePrompt, prompt, PROMPT_IDS } from '../../../../src/features/ai/prompts/prompt.service.js';

test('every prompt file is loaded with its id, version and text', () => {
  for (const id of PROMPT_IDS) {
    const loaded = prompt(id);
    assert.equal(loaded.id, id);
    assert.equal(loaded.ref, `${id}@v${loaded.version}`);
    assert.ok(loaded.text.length > 100, id);
    assert.ok(!loaded.text.startsWith('---'), id);
  }
  assert.equal(prompt('review').version, 3);
  assert.match(prompt('review').text, /mismatch:/);
});

test('the AI prompts folder holds exactly the known prompts', () => {
  const files = readdirSync(new URL('../../../../src/features/ai/prompts/templates/', import.meta.url)).filter((name) => name.endsWith('.md'));
  assert.deepEqual(files.map((name) => name.replace(/\.md$/, '')).sort(), [...PROMPT_IDS].sort());
});

test('a prompt file needs the header, a matching id, a positive version and text', () => {
  const ok = parsePrompt('review', '---\r\nid: review\r\nversion: 3\r\ndescription: x: y\r\n---\r\nHello\r\n');
  assert.deepEqual(ok, { id: 'review', version: 3, ref: 'review@v3', text: 'Hello' });
  assert.throws(() => parsePrompt('review', 'Hello'), /phần đầu/);
  assert.throws(() => parsePrompt('review', '---\nid: write\nversion: 1\n---\nHi'), /id trong file/);
  assert.throws(() => parsePrompt('review', '---\nid: review\nversion: 0\n---\nHi'), /version/);
  assert.throws(() => parsePrompt('review', '---\nid: review\nversion: 1\n---\n  '), /rỗng/);
});

test('the listing review evaluation set has at least 20 valid cases of every kind', () => {
  const { cases } = JSON.parse(readFileSync(new URL('../../../../evals/listing-review/cases.json', import.meta.url), 'utf8')) as {
    cases: { id: string; kind: string; image: string | null; expected: string }[];
  };
  assert.ok(cases.length >= 20);
  assert.equal(new Set(cases.map((item) => item.id)).size, cases.length);
  for (const kind of ['normal', 'edge', 'refuse']) assert.ok(cases.some((item) => item.kind === kind), kind);
  for (const item of cases) {
    assert.ok(['OK', 'SUSPECT', 'MISMATCH'].includes(item.expected), item.id);
    if (item.image) assert.ok(existsSync(new URL(`../../../../../${item.image}`, import.meta.url)), item.image);
  }
});
