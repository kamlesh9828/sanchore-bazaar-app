import fs from 'node:fs';
import vm from 'node:vm';
import assert from 'node:assert/strict';

const source = fs.readFileSync(new URL('../cloudflare-worker/worker.js', import.meta.url), 'utf8');
function extractFunction(name) {
  const match = source.match(new RegExp(`function ${name}\\([\\s\\S]*?\\n\\}`));
  assert.ok(match, `${name} must exist in Worker source`);
  return match[0];
}
const corsHeaders = source.match(/const CORS_HEADERS = \{[\s\S]*?\n\};/);
assert.ok(corsHeaders, 'CORS headers must exist');
const sandbox = { Headers, Response };
vm.createContext(sandbox);
vm.runInContext(`${corsHeaders[0]}\n${extractFunction('isAllowedBrowserOrigin')}\n${extractFunction('applyCors')}`, sandbox);

for (const origin of [
  'https://sanchorebazaar.bg5.net',
  'https://sanchorebazaar.eu.org',
  'https://sanchore-bazaar.pages.dev',
  'https://preview-123.sanchore-bazaar.pages.dev',
]) assert.equal(sandbox.isAllowedBrowserOrigin(origin), true, `${origin} must be allowed`);
for (const origin of [
  'https://attacker.example',
  'http://sanchorebazaar.bg5.net',
  'https://sanchorebazaar.bg5.net.attacker.example',
  'null',
  '',
]) assert.equal(sandbox.isAllowedBrowserOrigin(origin), false, `${origin} must be rejected`);

const allowed = sandbox.applyCors(new Response('ok', { status: 201 }), 'https://sanchorebazaar.bg5.net');
assert.equal(allowed.status, 201);
assert.equal(allowed.headers.get('Access-Control-Allow-Origin'), 'https://sanchorebazaar.bg5.net');
assert.equal(allowed.headers.get('Vary'), 'Origin');
const denied = sandbox.applyCors(new Response('no'), 'https://attacker.example');
assert.equal(denied.headers.get('Access-Control-Allow-Origin'), null, 'untrusted origin must not receive CORS permission');
assert.notEqual(denied.headers.get('Access-Control-Allow-Origin'), '*', 'wildcard CORS must never be emitted');

assert.match(source, /async function enforceRegistrationOtpIpLimit\([\s\S]*?15 \* 60 \* 1000[\s\S]*?count >= 10/,
  'OTP endpoint must retain per-IP 15-minute cap');
assert.match(source, /recentCount >= 5/, 'OTP endpoint must retain per-email 15-minute cap');
assert.match(source, /attempts >= 5/, 'OTP verification must retain attempt cap');
assert.match(source, /resendAt: now \+ 60 \* 1000/, 'OTP resend cooldown must remain active');
assert.match(source, /if \(request\.method === 'OPTIONS'\)[\s\S]*?isAllowedBrowserOrigin\(origin\)/,
  'preflight requests must enforce the same origin allowlist');

console.log('PASS: Worker CORS allowlist, response headers, no wildcard, and OTP abuse limits');
