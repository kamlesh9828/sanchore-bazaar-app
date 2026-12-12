import fs from 'node:fs';
import vm from 'node:vm';
import assert from 'node:assert/strict';

const source = fs.readFileSync(new URL('../cloudflare-worker/worker.js', import.meta.url), 'utf8');
const match = source.match(/function pointInPolygon\([\s\S]*?\n\}/);
assert.ok(match, 'pointInPolygon must exist in Worker source');
const pointInPolygon = vm.runInNewContext(`(${match[0]})`);
const square = [
  { latitude: 26.90, longitude: 72.80 },
  { latitude: 26.90, longitude: 72.90 },
  { latitude: 27.00, longitude: 72.90 },
  { latitude: 27.00, longitude: 72.80 },
];
assert.equal(pointInPolygon(26.95, 72.85, square), true, 'inside point must be accepted');
assert.equal(pointInPolygon(27.05, 72.85, square), false, 'outside point must be rejected');
assert.equal(pointInPolygon(26.95, 72.85, [{ latitude: 0, longitude: 0 }]), false, 'invalid polygon must be rejected');
assert.equal(pointInPolygon(26.95, 72.85, [{ latitude: 0, longitude: 0 }, { latitude: 'bad', longitude: 1 }, { latitude: 1, longitude: 1 }]), false, 'malformed coordinates must be rejected');
console.log('PASS: Worker service-area polygon logic (inside/outside/invalid/malformed)');

const unitMatch = source.match(/function normalizeProductUnit\(value\)\s*\{[\s\S]*?\n\}/);
assert.ok(unitMatch, 'normalizeProductUnit must exist in Worker source');
const normalizeProductUnit = vm.runInNewContext(`(${unitMatch[0]})`);
for (const [input, expected] of [['pcs', 'piece'], ['पीस', 'piece'], ['किलोग्राम', 'kg'], ['ग्राम', 'gram'], ['liter', 'litre'], ['मिलीलीटर', 'ml'], ['पैकेट', 'pack'], ['दर्जन', 'dozen'], ['डिब्बा', 'box'], ['बोतल', 'bottle'], ['गट्ठर', 'bundle']]) {
  assert.equal(normalizeProductUnit(input), expected, `unit alias ${input} must normalize to ${expected}`);
}
const allowedMatch = source.match(/const allowedUnits = \[(.*?)\];/s);
assert.ok(allowedMatch, 'Worker product unit allowlist must exist');
const allowedUnits = [...allowedMatch[1].matchAll(/'([^']+)'/g)].map(x => x[1]);
assert.equal(allowedUnits.length, 10, 'exactly ten canonical product units must be accepted');
assert.ok(allowedUnits.includes('bundle') && !allowedUnits.includes('unknown-unit'), 'unit allowlist must reject unsupported units');
console.log('PASS: Worker product unit aliases and ten-unit allowlist');
