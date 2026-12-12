import fs from 'node:fs';
import assert from 'node:assert/strict';

const worker = fs.readFileSync(new URL('../cloudflare-worker/worker.js', import.meta.url), 'utf8');
const main = fs.readFileSync(new URL('../lib/main.dart', import.meta.url), 'utf8');
const rules = fs.readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8');

function functionSource(name) {
  const start = worker.indexOf(`async function ${name}(`);
  assert.notEqual(start, -1, `${name} must exist`);
  const next = worker.indexOf('\nasync function ', start + 1);
  return worker.slice(start, next < 0 ? worker.length : next);
}

const adminEndpoints = [
  ['adminCreateShop', '/api/admin/createShop'],
  ['adminUpdateShop', '/api/admin/updateShop'],
  ['adminSetShopStatus', '/api/admin/setShopStatus'],
  ['adminArchiveShop', '/api/admin/archiveShop'],
  ['adminDeactivateStaff', '/api/admin/deactivateStaff'],
  ['adminReactivateStaff', '/api/admin/reactivateStaff'],
];
for (const [fn, route] of adminEndpoints) {
  assert.match(functionSource(fn), /requireRole\(env, uid, token, 'admin'\)/, `${fn} must require an approved Admin role`);
  const routeLine = worker.split('\n').find(line => line.includes(`'${route}'`));
  assert.ok(routeLine, `${route} must be routed`);
  assert.match(routeLine, /auditedAdminAction\(/, `${route} mutations must be audit wrapped`);
}

const archive = functionSource('adminArchiveShop');
assert.match(archive, /firestoreList\(env, 'orders'/, 'shop archive must inspect orders');
assert.match(archive, /firestoreList\(env, 'shopkeeper_settlements'/, 'shop archive must inspect settlements');
assert.match(archive, /openOrders\.length \|\| unpaid\.length/, 'shop archive must block unresolved orders or settlements');
assert.match(archive, /archived: true/, 'shop removal must preserve historical records using archive');
assert.doesNotMatch(archive, /deleteDocument\(/, 'shop archive must not destructively delete shop history');

const deactivate = functionSource('adminDeactivateStaff');
assert.match(deactivate, /target\.data\.role === 'delivery'/, 'delivery deactivation must inspect assigned orders');
assert.match(deactivate, /target\.data\.role === 'shopkeeper'/, 'shopkeeper deactivation must inspect owned shops');
assert.match(deactivate, /activeOrders\.length \|\| unpaid\.length/, 'shopkeeper deactivation must block outstanding obligations');
assert.match(deactivate, /assigned\.length\)/, 'delivery deactivation must block open assigned orders');

assert.match(rules, /match \/admin_audit_logs\/\{logId\}[\s\S]*?allow read: if admin\(\);[\s\S]*?allow create, update, delete: if false;/,
  'audit log must be Admin-readable and immutable to clients');
assert.match(rules, /match \/shops\/\{shopId\}[\s\S]*?allow create, update, delete: if false;/,
  'shop writes must remain Worker-only');
assert.match(rules, /match \/users\/\{userId\}[\s\S]*?allow create: if false;/,
  'user profile creation must remain Worker-only after OTP verification');

assert.match(main, /class AdminShopManagement/, 'Admin shop management UI must exist');
assert.match(main, /class AdminDeliveryManagement/, 'Admin delivery management UI must exist');
assert.match(main, /सभी दुकानें – पूरा मैनेजमेंट/, 'Admin panel must expose shop management');
assert.match(main, /सभी Delivery Boy – पूरा मैनेजमेंट/, 'Admin panel must expose delivery management');

console.log('PASS: Admin shop/delivery endpoints require Admin and audit wrapping');
console.log('PASS: shop archive preserves history and blocks open orders/unpaid settlements');
console.log('PASS: staff deactivation protects active delivery orders and shopkeeper obligations');
console.log('PASS: Firestore client rules keep Admin audit/shop/profile writes protected');
console.log('PASS: Admin shop and delivery management screens remain connected to Admin Panel');
