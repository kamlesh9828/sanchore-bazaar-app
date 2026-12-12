# Sanchore Bazaar – Build से पहले जरूरी सेटअप

इस source update में Reward Wallet, AdMob SSV verification, OTP profile security और READY-only delivery dispatch के बदलाव जोड़े गए हैं। Build अभी नहीं किया गया है। Live app चलाने से पहले नीचे के server/account steps जरूरी हैं।

## 1. Cloudflare Worker deploy
1. Cloudflare Dashboard → Workers & Pages → `sanchore-bazaar-api` खोलें।
2. इस ZIP के `cloudflare-worker/worker.js` का पूरा नया code deploy करें।
3. पुराने Secrets/Variables को delete या replace न करें।
4. Plain variable जोड़ें: `ADMOB_REWARDED_AD_UNIT_ID` = `ca-app-pub-6141339446909248/2536203308`.
5. Worker का `/health` खोलकर `serviceAccountConfigured`, `emailOtpConfigured` और `paytmConfigured` जाँचें।

## 2. AdMob में Server-Side Verification
1. AdMob → Apps → Sanchore Bazaar → Rewarded ad unit खोलें।
2. Advanced settings → Server-side verification में जाएँ।
3. Callback URL डालें:
   `https://sanchore-bazaar-api.kamlesh9828-kp.workers.dev/api/admob/ssv`
4. Verify URL दबाएँ, फिर Use verified URL और Save करें।
5. ऐप में ग्राहक खुद वीडियो चलाएगा। Google का signed callback सही होने पर ही Worker 1 पॉइंट देगा।

## 3. Firebase Firestore Rules publish
1. Firebase Console → Firestore Database → Rules खोलें।
2. ZIP का `firestore.rules` पूरा replace करके Publish करें।
3. इससे customer/staff profile creation Worker से OTP जाँचकर होगा; reward balance और reward history client से बदली नहीं जा सकेगी।

## 4. Delivery Cron
Cloudflare Worker → Settings → Triggers → Cron Triggers में `* * * * *` सक्रिय रखें। READY ऑर्डर पर तत्काल offer भी भेजा जाता है; Cron expired offer और retry के लिए fallback है।

## 5. ByteLabs Email OTP
Worker में पहले से उपयोग किए जा रहे ये values मौजूद और सही होने चाहिए:
- Secret: `BYTELABS_MAIL_KEY`
- Secret: `OTP_HASH_SECRET`
- Variable: `BYTELABS_FROM_EMAIL`

API key केवल Cloudflare Secret में रखें, Flutter source या chat में नहीं। `/health` में `emailOtpConfigured: true` आना चाहिए।

## 6. Live test checklist (Build के बाद)
- नए customer email पर OTP आए; गलत/expired OTP से registration न हो।
- Shopkeeper और delivery registration भी OTP के बिना profile न बनाए।
- Customer एक Rewarded Video पूरा करे; SSV verification के बाद wallet में ठीक 1 point जुड़े।
- उसी SSV callback को दोबारा भेजने पर दूसरा point न जुड़े।
- 100 पॉइंट = ₹1 की दर से छूट दिखे; एक ऑर्डर में छूट सामान के कुल मूल्य की अधिकतम 25% हो; इस्तेमाल हुए पॉइंट balance से घटें और इतिहास में दिखें।
- भुगतान हो चुके विज्ञापन कैंपेन को हटाने/उसी कैंपेन पर दोबारा शुल्क लगाने की कोशिश अस्वीकार हो।
- Admin की "मेरी कमाई और भुगतान" रिपोर्ट में विज्ञापन भुगतान, कमीशन, प्लेटफ़ॉर्म शुल्क और दुकानदार/डिलीवरी की बाकी देनदारी अलग-अलग दिखे।
- Shopkeeper order READY करे; nearest fresh-GPS approved online rider को 60-second offer मिले। Preparing status पर offer न मिले। Reject/expiry पर अगला rider खोजा जाए।
- Banner, interstitial और App Open ads approved/fill के साथ दिखें; checkout/payment के बीच interstitial न आए।

## v22 अतिरिक्त जाँच
- Rewarded Ads से मिले पॉइंट उसी ग्राहक के खाते में रहें; उन्हें नकद या दूसरे खाते में ट्रांसफर न किया जा सके।
- Rewarded Ad छूट 25% की सर्वर सीमा से अधिक न हो, चाहे ग्राहक modified app से अधिक पॉइंट भेजे।
- विज्ञापनदाता Paytm भुगतान केवल आपके अपने `PAYTM_MID` वाले स्वीकृत Merchant खाते में जाए।

## अभी क्या verify नहीं हुआ
- इस environment में Flutter/Dart SDK उपलब्ध नहीं था, इसलिए `flutter analyze`, APK build और device test नहीं किए गए।
- Worker JavaScript syntax check और AdMob SSV ECDSA signature-conversion self-test पास हुए। वास्तविक Cloudflare deploy, AdMob Console verification, Firebase Rules publish, ByteLabs delivery और live GPS/payment tests account access के बिना यहाँ से नहीं किए जा सकते।

## 7. Website Checkout
- `website/index.html` में अब cart checkout Worker `/api/createOrder` से जुड़ा है। ग्राहक का पता, PIN code, नाम और मोबाइल लिया जाता है; browser location भी उपलब्ध हो तो भेजी जाती है।
- COD ऑर्डर Worker stock/service-area checks के बाद बनाता है। Paytm चुनने पर hosted Paytm page खुलता है और parent website server-side verification endpoint चलाती है।
- Hosting पर इस फ़ाइल को website root `index.html` के रूप में publish करें। पहले Paytm STAGING में पूरा flow जाँचें; production credentials तभी लगाएँ जब Paytm account सक्रिय हो।


## 8. Version 1.2.22+46 — एक साथ Deployment Checklist

### Cloudflare Worker
- [ ] `cloudflare-worker/worker.js` का पूरा 1.2.22+46 code मौजूदा `sanchore-bazaar-api` Worker पर deploy करें।
- [ ] पुराने Variables/Secrets सुरक्षित रखें; कोई नया secret इस update के लिए नहीं जोड़ा गया।
- [ ] `/health` जाँचें। Worker में अब केवल full-order refund approval/payment, expiry checkout guard और rapid duplicate-order risk log शामिल हैं।
- [ ] Worker URL पर एक test order बनाकर उसी cart/address/payment method से 90 सेकंड के अंदर दोबारा submit करें; दूसरा प्रयास reject होना चाहिए और Admin risk log में event आना चाहिए।

### Firebase Firestore
- [ ] इस ZIP की पूरी `firestore.rules` Firebase Console → Firestore Database → Rules में publish करें।
- [ ] Rules publish के बाद customer केवल पूरे ऑर्डर का refund request Worker `/api/requestRefund` से भेज सके; client से refundRequests/refund status/refund obligation create/update/delete न हो सके।
- [ ] `order_risk_events` केवल Admin पढ़ सके; client कोई risk event create/update/delete न कर सके।
- [ ] `product_history` पर client create/update/delete बंद और Admin/संबंधित shopkeeper read चालू हो।
- [ ] Firebase Emulator या test project में नीचे दिए refund cases चलाएँ।

### Cloudflare Pages / Website
- [ ] `website/index.html` और `website/` के बाकी legal/config pages को website hosting पर publish करें।
- [ ] Website customer login से My Orders खोलें; order-linked support ticket भेजें।
- [ ] Delivered + paid order पर पूरे ऑर्डर का refund request भेजें; एक ही समय में दूसरा request reject होना चाहिए।
- [ ] Expired product website catalog में न दिखे; Worker checkout पर भी उसे reject करे।
- [ ] नया product ग्राहक catalog में Admin approval के बाद ही दिखे; price/details edit pending रहते हुए पुरानी listing hide हो और rejection पर पुरानी approved details लौटें।
- [ ] Shopkeeper product history में price/stock edits, purchases, order stock reservation और cancellation/payment-failure stock restoration दर्ज दिखें।

### Flutter Android
- [ ] FlutLab/Flutter SDK में `flutter pub get` चलाएँ।
- [ ] `flutter analyze` और Android debug build चलाएँ; release build से पहले अपनी private upload keystore और `android/key.properties` configure करें।
- [ ] Customer order detail से full-order refund request; shopkeeper पूरे ऑर्डर के वापस मिलने और sealed/opened/damaged स्थिति की जाँच; Admin full-order approval; फिर अलग payment reference दर्ज करके refund paid flow जाँचें।
- [ ] Full-order refund approval पर redeemed wallet points की पूरी पात्र राशि ग्राहक wallet में वापस आए; 100 points = ₹1 ledger history में सही दिखे।
- [ ] एक ऑर्डर पर duplicate full-order approval reject हो; approved full refund के बाद नया request reject हो।
- [ ] Refund approval पर order `full_due`/full-refund status में जाए; भुगतान दर्ज होने पर obligation `paid` हो।
- [ ] Shopkeeper/Admin reports में low stock और अगले 30 दिन/expired items के alerts जाँचें।
- [ ] COD collection, UTR duplicate prevention और bank-statement verification का test करें।
- [ ] Admin delivery area में State, District, City/Town, PIN भरकर Map पर कम-से-कम 3 boundary points और Radius सेव करें; अंदर/बाहर के GPS test points से Worker validation जाँचें।

### बाहरी भुगतान / विज्ञापन
- [ ] Paytm अभी configured/verified न हो तो COD test करें; Paytm production payment का दावा न करें।
- [ ] AdMob ad units की review/fill स्थिति अलग से जाँचें; source code में ID होने से live ad fill या earnings की गारंटी नहीं होती।
- [ ] Cloudflare Cron `* * * * *` पहले से active हो, यह verify करें।

**महत्वपूर्ण:** इस source archive में live Firebase/Cloudflare/Paytm/AdMob account operations नहीं किए गए हैं। इन checkboxes को पूरा किए बिना production deployment verified नहीं माना जाएगा।


## 9. Version 1.2.23+47 — Refund UI और Admin Audit Log
- [ ] `cloudflare-worker/worker.js` का नया 1.2.23+47 code मौजूदा `sanchore-bazaar-api` Worker पर deploy करें।
- [ ] `firestore.rules` Firebase Console में publish करें; `admin_audit_logs` केवल Admin पढ़ सकता है और client write बंद है।
- [ ] Android app का नया APK/AAB build करें।
- [ ] एक test Admin action करें और Admin Dashboard में “एडमिन गतिविधि लॉग” खोलकर entry जाँचें।


## 10. Version 1.3.0+50 — Static Website + PWA
- [ ] Cloudflare Pages project में Root directory `website` रखें; Flutter का `web` folder न चुनें।
- [ ] Static website के लिए Build command खाली और Build output directory `.` रखें।
- [ ] Preview deployment पर `/`, `/faq`, `/contact`, `/privacy`, `/terms`, `/refund`, `/shipping` routes खोलें। `website/_redirects` और `website/_headers` इसी ZIP में हैं।
- [ ] मोबाइल Chrome पर वेबसाइट install prompt/PWA icon जाँचें। Offline page केवल cached static shell दिखाएगा; live products, login, checkout और orders के लिए internet जरूरी है।
- [ ] Logged-in customer का cart `carts/{uid}/items` और favorites `users/{uid}/favorites` के माध्यम से वेबसाइट और Android app में sync हों; अलग test customer से add/update/remove दोनों तरफ जाँचें।
- [ ] दो अलग customer accounts से एक ही browser में login/logout करके जाँचें कि पहले ग्राहक का cart/favorites दूसरे ग्राहक को न दिखे।
- [ ] Website की product categories Android shopkeeper form के Hindi category values से match होनी चाहिए।
- [ ] Website API key `website/firebase-config.js` में Browser-restricted Firebase key हो; Android key और Worker secrets यहाँ न रखें।
- [ ] Cloudflare Pages पर नया deploy करने के बाद ही sitemap URL को Search Console में submit करें।

**ध्यान दें:** Static storefront और Flutter Web app दो अलग web deliverables हैं। Static storefront का source `website/` है; Flutter Web app का source `lib/` + `web/` है।


## 11. Version 1.4.0+51 — Security regression checks
- [ ] `bash scripts_check_project.sh` चलाएँ; Worker service-area, product-unit, CORS origin allowlist और OTP rate-limit checks सभी PASS होने चाहिए।
- [ ] GitHub Actions में push/pull request पर `test_worker_logic.mjs` और `test_worker_security.mjs` दोनों PASS देखें।
- [ ] Cloudflare Worker deploy के बाद browser से production domain पर preflight और किसी untrusted origin से denied CORS व्यवहार जाँचें। यह source test live deployment का विकल्प नहीं है।

## 12. Version 1.5.0+52 — 10 टेस्ट दुकानें
- [ ] `cloudflare-worker/worker.js` का नया code Worker पर deploy करें; दोनों Admin-only routes `/api/admin/seedDemoShops` और `/api/admin/deleteDemoShops` deploy होने चाहिए।
- [ ] नया Android build install करें और Admin account से Admin Panel खोलें। “टेस्ट दुकानें (10)” सेक्शन में “10 टेस्ट दुकानें जोड़ें” दबाएँ।
- [ ] Worker response में 10 दुकानें और 30 प्रोडक्ट की पुष्टि करें। सभी दुकानों के नाम TEST से शुरू होंगे और ग्राहक सूची में TEST badge दिखेगा।
- [ ] Customer test account से दुकानें/प्रोडक्ट browse करें; वास्तविक ग्राहक खाते से ही cart, COD checkout और order flows test करें। टेस्ट पेमेंट के लिए live Paytm/वास्तविक भुगतान का उपयोग न करें।
- [ ] इन दुकानों के लिए अलग वास्तविक shopkeeper login नहीं बनाया गया है; इसलिए shopkeeper login/approval और shopkeeper-only actions अलग approved test staff account से जाँचें।
- [ ] Play Store release से पहले Admin Panel के इसी सेक्शन में “टेस्ट दुकानें हटाएँ” दबाएँ। यह केवल `isDemoShop=true` दुकानों और प्रोडक्ट को हटाता है; असली दुकानें नहीं हटाता।
- [ ] हटाने के बाद Admin Panel में test shop count शून्य और customer app में कोई TEST दुकान न दिखे, यह verify करें।

**महत्वपूर्ण:** Source ZIP में demo data seed/cleanup सुविधा शामिल है; Firestore में 10 दुकानें अपने-आप नहीं लिखी जातीं। पहले Worker deploy और फिर Admin Panel का seed button दबाना जरूरी है।
