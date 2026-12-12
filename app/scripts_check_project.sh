#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
node --check cloudflare-worker/worker.js
node scripts/test_worker_logic.mjs
node scripts/test_worker_security.mjs
node scripts/test_admin_management_security.mjs
python3 scripts/test_flutter_auth_contract.py
node --check website/firebase-config.js
python3 - <<'PY'
import json
import xml.etree.ElementTree as ET
from pathlib import Path
json.loads(Path('android/app/google-services.json').read_text())
json.loads(Path('pubspec.lock').read_text()) if False else None
ET.parse('android/app/src/main/AndroidManifest.xml')
ET.parse('website/sitemap.xml')
for page in ['privacy.html','terms.html','refund.html','shipping.html']:
    source = Path('website', page).read_text()
    assert 'rel=\"canonical\"' in source and 'name=\"description\"' in source, f'SEO metadata missing: {page}'
print('JSON/XML and website SEO checks passed.')
PY

python3 - <<'PY2'
import json
from pathlib import Path
site=Path('website')
manifest=json.loads((site/'manifest.webmanifest').read_text())
assert manifest['name'].startswith('Sanchore Bazaar') and len(manifest['icons']) >= 4
for name in ['sw.js','_redirects','_headers','404.html','offline.html','faq.html','contact.html','favicon.png','email-logo.png']:
    assert (site/name).is_file(), f'Missing website asset: {name}'
html=(site/'index.html').read_text()
for category in ['फल','सब्ज़ियाँ','किराना','दूध एवं डेयरी','बेकरी','घरेलू सामान','पेय पदार्थ','अन्य']:
    assert f'data-cat="{category}"' in html, f'Website category missing: {category}'
for route in ['/faq','/contact','/privacy','/terms','/refund','/shipping']:
    assert route in (site/'_redirects').read_text(), f'Cloudflare Pages route missing: {route}'
assert 'application/ld+json' in html and 'manifest.webmanifest' in html
import xml.etree.ElementTree as ET
ET.parse(site/'sitemap.xml')
print('Website PWA, Hindi category alignment, Pages routing and SEO checks passed.')
PY2
node --check website/sw.js
python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Scripts(HTMLParser):
    def __init__(self):
        super().__init__(); self.active=False; self.buf=[]; self.items=[]
    def handle_starttag(self, tag, attrs):
        if tag == 'script': self.active=dict(attrs).get('type') != 'application/ld+json'; self.buf=[]
    def handle_endtag(self, tag):
        if tag == 'script' and self.active:
            value=''.join(self.buf).strip()
            if value: self.items.append(value)
            self.active=False
    def handle_data(self, data):
        if self.active: self.buf.append(data)
p=Scripts(); p.feed(Path('website/index.html').read_text())
for i, source in enumerate(p.items): Path(f'/tmp/sanchore-bazaar-site-{i}.js').write_text(source)
print(f'Extracted {len(p.items)} inline website script(s).')
PY
for file in /tmp/sanchore-bazaar-site-*.js; do node --check "$file"; done
if command -v flutter >/dev/null 2>&1; then
  flutter analyze
else
  echo 'Flutter/Dart SDK unavailable: Flutter analyze/build not run.'
fi
python3 - <<'PY'
from pathlib import Path
build = Path('android/app/build.gradle.kts').read_text()
workflow = Path('.github/workflows/flutter-check.yml').read_text()
assert 'signingConfigs.getByName("debug")' not in build, 'Release build must not use debug signing.'
assert 'signingConfig = if (releaseSigningFile.exists())' in build, 'Release signing must require owner key.properties.'
assert "if: steps.web_build.outputs.built == 'true'" in workflow, 'Web artifact upload must require a successful configured-key build.'
assert not Path('android/key.properties').exists(), 'Do not package private signing properties.'
assert not list(Path('android').glob('*.jks')) and not list(Path('android').glob('*.keystore')), 'Do not package private keystores.'
print('Release-signing safety and CI configuration checks passed.')
PY

python3 - <<'PY'
import json
from pathlib import Path
worker = Path('cloudflare-worker/worker.js').read_text()
rules = Path('firestore.rules').read_text()
refund_service = Path('lib/services/refund_service.dart').read_text()
website = Path('website/index.html').read_text()
pubspec = Path('pubspec.yaml').read_text()
checks = {
    'full-order-only refund approval': 'createFullOrderRefundRequest' in worker and "refundType: 'full_order'" in worker and 'item-wise/partial refund बंद है' in worker,
    'full-order refund obligation ledger': 'refundOutstandingAmount' in worker and "orderRefundStatus = approve ? 'full_due'" in worker,
    'wallet point restoration on refund': 'refund_wallet_restore' in worker,
    'expiry date checkout guard': 'product.expiryDate' in worker,
    'rapid duplicate order guard': 'rapid_duplicate_order_attempt' in worker,
    'admin-only risk event read rule': 'match /order_risk_events/' in rules and 'allow read: if admin()' in rules,
    'refund writes are Worker-only': 'allow create, update, delete: if false;' in rules and 'Full-order refund requests are created atomically' in rules,
    'customer full-order refund payload': "WorkerApi.post('/api/requestRefund'" in refund_service and 'requestedItems' not in refund_service,
    'website order refund and support forms': 'data-refund-form' in website and 'data-support-form' in website,
    'website favorites sync with Android account': 'syncFavoritesForUser' in website and 'collection("favorites")' in website and 'product_' in website,
    'website cart sync with Android account': 'syncCartForUser' in website and 'collection("carts")' in website and 'quantity:safeQuantity' in website and 'match /carts/{userId}/items/{productId}' in rules,
    'website cart/favorites account isolation': 'activeAccountUid' in website and 'sb_cart_user_${user.uid}' in website and 'sb_wishlist_user_${user.uid}' in website,
    'website OTP logo asset and CORS origins': Path('website/email-logo.png').is_file() and 'https://sanchorebazaar.eu.org' in worker and 'https://sanchorebazaar.bg5.net' in worker,
    'website localized order/payment labels': 'function orderStatusLabel(value,deliveryBoyId)' in website and 'function paymentStatusLabel(value)' in website and 'unitLabel(i.unit)' in website,
    'Admin product approval endpoint': 'adminReviewProduct' in worker and "/api/admin/reviewProduct" in worker,
    'product price/stock history': 'product_history' in worker and 'productStockHistoryWrite' in worker,
    'mapped PIN/radius service areas': 'pointInPolygon' in worker and 'radiusKm' in worker and 'polygon' in worker,
    'Android guest browse with login gate': 'guestMode' in Path('lib/main.dart').read_text() and 'ऑर्डर करने के लिए पहले लॉगिन करें' in Path('lib/main.dart').read_text(),
    'updated package version': 'version: 1.6.3+56' in pubspec,
    'Android email OTP input clearly prompts for six digits': "hintText: 'यहाँ 6 अंकों का कोड डालें'" in Path('lib/widgets/registration_otp_section.dart').read_text() and 'FilteringTextInputFormatter.digitsOnly' in Path('lib/widgets/registration_otp_section.dart').read_text(),
    'Website email OTP input clearly prompts for six digits': 'placeholder="यहाँ 6 अंकों का कोड डालें"' in website,
    'ten tagged demo shops and 30 demo products': 'DEMO_SHOPS = [' in worker and worker.count("id: 'demo_shop_") == 10 and 'productCount: DEMO_SHOPS.reduce' in worker,
    'admin-only demo shop seed and cleanup routes': '/api/admin/seedDemoShops' in worker and '/api/admin/deleteDemoShops' in worker and 'async function adminSeedDemoShops' in worker and 'async function adminDeleteDemoShops' in worker,
    'demo cleanup only deletes explicitly tagged records': 'x.data.isDemoShop === true' in worker[worker.find('async function adminDeleteDemoShops'):worker.find('// ADMIN: create a campaign')],
    'Admin UI can seed and remove demo shops': 'AdminDemoShopTools' in Path('lib/main.dart').read_text() and 'deleteDemoShops()' in Path('lib/services/admin_service.dart').read_text(),
    'demo shops visibly marked in customer app': "shop['isDemoShop'] == true" in Path('lib/main.dart').read_text() and "'TEST'" in Path('lib/main.dart').read_text(),
    'Flutter Web uses marketplace brand colors': json.loads(Path('web/manifest.json').read_text())['theme_color'] == '#124b35' and 'name="theme-color" content="#124b35"' in Path('web/index.html').read_text(),
    'website categories match app form': all(x in Path('lib/widgets/add_product_dialog.dart').read_text() and f'data-cat=\"{x}\"' in website for x in ['फल','सब्ज़ियाँ','किराना','दूध एवं डेयरी','बेकरी','घरेलू सामान','पेय पदार्थ','अन्य']),
    'localized unit labels in app and website': all(x in Path('lib/screens/extended_screens.dart').read_text() for x in ["AppLabels.unitLabel(item['unit'])", "AppLabels.unitLabel(x['unit'])"]) and 'function unitLabel(value)' in website and 'unitLabel(p.unit)' in website and 'unitLabel(i.unit)' in website,
    'product category dropdown and ten unit choices': 'DropdownButtonFormField<String>' in Path('lib/widgets/add_product_dialog.dart').read_text() and all(x in Path('lib/widgets/add_product_dialog.dart').read_text() for x in ['kg', 'gram', 'litre', 'ml', 'piece', 'pack', 'dozen', 'box', 'bottle', 'bundle']),
    'Worker validates ten product units': all(x in worker[worker.find('async function saveProduct'):worker.find('async function adminReviewProduct')] for x in ["'piece'", "'kg'", "'gram'", "'litre'", "'ml'", "'pack'", "'dozen'", "'box'", "'bottle'", "'bundle'"]),
    'Android refund button hidden after approval': "x['refundApproved'] != true" in Path('lib/screens/extended_screens.dart').read_text() and "x['refundFullyCompleted'] != true" in Path('lib/screens/extended_screens.dart').read_text() and 'num.tryParse((x[' in Path('lib/screens/extended_screens.dart').read_text(),
    'Admin audit logs are Worker-only and admin-readable': 'match /admin_audit_logs/{logId}' in rules and 'allow read: if admin();' in rules and 'allow create, update, delete: if false;' in rules,
    'Admin mutation audit writer and dashboard viewer': 'async function auditedAdminAction' in worker and 'admin_audit_logs/' in worker and 'class AdminAuditLogScreen' in Path('lib/screens/extended_screens.dart').read_text() and 'const AdminAuditLogScreen()' in Path('lib/main.dart').read_text(),
    'Admin full shop management endpoints are audited': all(x in worker for x in ['async function adminCreateShop', 'async function adminUpdateShop', 'async function adminSetShopStatus', 'async function adminArchiveShop', '/api/admin/createShop', '/api/admin/updateShop', '/api/admin/setShopStatus', '/api/admin/archiveShop']),
    'Admin shop UI supports add edit pause archive and history': all(x in Path('lib/main.dart').read_text() for x in ['class AdminShopManagement', 'दुकान जोड़ें', 'बंद करें', 'चालू करें', 'Archive', 'ऑर्डर इतिहास']),
    'Admin delivery staff management UI': 'class AdminDeliveryManagement' in Path('lib/main.dart').read_text() and 'deliveryAvailable' in Path('lib/main.dart').read_text() and 'setStaffStatus' in Path('lib/services/admin_service.dart').read_text(),
    'Staff deactivation blocks unresolved orders and shop settlements': 'पहले ${assigned.length} सक्रिय ऑर्डर' in worker and 'activeOrders.length || unpaid.length' in worker and "target.data.role === 'delivery'" in worker,
    'Shop archive preserves records and blocks open orders/unpaid settlements': "archived: true" in worker and 'shopkeeper_settlements' in worker and 'openOrders.length || unpaid.length' in worker,
}
for label, passed in checks.items():
    print(('PASS' if passed else 'FAIL') + ': ' + label)
if not all(checks.values()):
    raise SystemExit(1)
PY
