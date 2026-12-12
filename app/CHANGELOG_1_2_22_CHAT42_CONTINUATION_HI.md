# Sanchore Bazaar 1.2.22+46 — Chat 42 Continuation

## किए गए source बदलाव

0. Android में guest browsing जोड़ी गई: बिना login दुकान और product catalog देख सकते हैं; cart/order action से पहले login जरूरी है। Website public browsing और login-protected checkout जारी रखती है।
1. Refund flow Android, Website और Worker में full-order only रखा गया। ग्राहक item/quantity चुन नहीं सकता। Worker full order + paid/delivered status जाँचकर pending lock बनाता है। Shopkeeper पूरे ऑर्डर की वापसी और sealed/opened/damaged स्थिति दर्ज करता है; Admin full-order approval करता है। पुराने item-wise requests को नई approval/inspection से block किया गया।
2. Refund obligation payment में केवल full-order approved refunds को paid किया जा सकता है; नए code path से `partial_due`/`partial_paid` status नहीं बनते। Duplicate request/approval/payment-reference guards बने रहते हैं।
3. New product creation Admin approval के बिना customer catalog में नहीं दिखती। Existing product की price/name/category/unit/expiry/emoji changes `pendingChanges` में जाती हैं और Admin approval के बाद ही लागू होती हैं; rejection पर previous approved listing restore होती है।
4. Immutable `product_history` records product submission, price/details proposals, stock updates, order stock reservations, purchases/restocking, rejected/cancelled order restoration, और Paytm failed/expired payment stock restoration के लिए जोड़े गए। Shopkeeper product list से price/stock history खोल सकता है; Admin dashboard में pending product approval queue है।
5. Product photos/camera/gallery upload path हटाया गया; product catalog emoji/visual-only है। Advertisement creative images अलग से उपलब्ध रहती हैं।
6. Admin delivery-area editor में State, District, City, Town/Village, PIN, map polygon drawing और GPS radius जोड़े गए। Worker checkout पर matching PIN के साथ GPS point को polygon और radius दोनों से जाँचता है। Existing PIN-only/radius-only areas का backward compatibility रखा गया और पुराने PIN-only area को map boundary से upgrade किया जा सकता है।
7. Paytm/COD, existing settlement, delivery payout, bank reconciliation, AdMob rewarded SSV, email OTP, customer tracking/support/favorites, expiry alerts, duplicate-order risk checks और website legal pages को सुरक्षित रखा गया।

## Validation

- `node --check cloudflare-worker/worker.js` पास।
- `scripts_check_project.sh` में Worker/website JS, JSON/XML, release-signing safety और source assertions पास।
- Polygon boundary self-test (inside/outside/invalid polygon) पास।
- 67 statically detected Dart Worker API routes के लिए Worker dispatch handlers मौजूद; missing route नहीं मिला।
- इस editing environment में Flutter/Dart SDK उपलब्ध नहीं है; `flutter analyze`, `flutter test`, Android APK/AAB build और वास्तविक device test नहीं चले।
- Firebase Rules emulator/live, Cloudflare deploy, Paytm staging/production, AdMob fill/SSV, ByteLabs OTP delivery और GPS checkout का live integration test बाकी है।

## Deployment

इस source update के लिए `cloudflare-worker/worker.js` और `firestore.rules` दोनों publish करें। Worker deploy और Rules publish के बाद test project/device पर full-order refund, product approval/history, PIN + polygon + radius, COD, Paytm staging, bank reconciliation और delivery assignment के end-to-end tests करें।
