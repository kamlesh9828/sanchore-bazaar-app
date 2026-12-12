# Firebase Firestore Rules Audit — Sanchore Bazaar

## जाँची गई फाइलें
- `firebase.json`
- `firestore.rules`
- Flutter के Firestore services/screens
- Website के Firestore read/auth flows
- Cloudflare Worker के registration, order, payment और reward write routes

## निष्कर्ष
मौजूदा `firestore.rules` में default-deny catch-all है और महत्वपूर्ण financial/security collections के direct client writes बंद हैं। Registration profile, orders, products, shops, payment sessions, reward transactions, reward sessions, platform ledger और ad events जैसे sensitive writes Worker-only रखे गए हैं। यह design Worker के server-side Firebase service-account writes के अनुरूप है।

### Rule-to-code checks
- `users/{uid}`: client profile creation बंद; Worker registration OTP / Google verified-email के बाद profile बनाता है। User self-update केवल सीमित profile fields तक है।
- `email_registration_otps`: कोई client rule नहीं; catch-all deny लागू है। Worker service account से OTP records पढ़ता/लिखता है।
- `orders`, `products`, `shops`, `payment_sessions`: direct client writes बंद; app Worker APIs का उपयोग करता है।
- `reward_transactions`, `reward_sessions`, `ad_events`, `platform_ledger`: client writes बंद; reward credit AdMob SSV Worker द्वारा होता है।
- `users/{uid}/addresses` और `favorites`: केवल उसी UID को access।
- `carts/{uid}/items`: केवल उसी UID को access।
- `complaints`, `support_tickets`, `cancellationRequests`, `refundRequests`: create/read conditions user ownership से बंधी हैं; review/update Worker या admin के अधीन है।
- `expenses`, `customer_credit`, `customer_credit_payments`, `suppliers`, `supplier_transactions`: approved shopkeeper role और shopkeeper UID से access सीमित है।
- `reviews`: create के लिए delivered order, matching customer, shop और 1–5 rating की जाँच है।
- `promotions`, `coupons`, `offers`, `ad_settings`: admin-only writes।

## ध्यान देने योग्य बातें
1. `firestore.rules` syntax और logic का source review किया गया है, लेकिन इस environment में Firebase CLI / Rules Emulator उपलब्ध नहीं था। इसलिए emulator-based automated rules tests नहीं चलाए जा सके।
2. Firebase Console में rules publish नहीं किए गए हैं। ZIP में मौजूद `firestore.rules` को Firebase Console → Firestore Database → Rules में publish करना बाकी है।
3. App की product/shop/ad images Cloudinary upload flow से जाती हैं; इस source में Firebase Storage upload उपयोग नहीं मिला। इसलिए `storage.rules` इस package में नहीं जोड़ी गई।
4. Rules deploy करने के बाद customer, shopkeeper, delivery, admin, address/favorites, complaint, review, cancellation/refund, order और reward flows का वास्तविक Firebase test करना आवश्यक है।
5. Rules में कोई अनुमानित loosening नहीं की गई। Sensitive collections पर `allow write: if false` को हटाना सुरक्षा कम करेगा।

## Publish करने से पहले
- Firebase Console में सही project `sanchore-bazaar` चुना है यह जाँचें।
- ZIP के `firestore.rules` को पूरा replace करके Publish करें।
- Publish के बाद ऐप/वेबसाइट में ऊपर दिए गए flows जाँचें।
