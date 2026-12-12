# Sanchore Bazaar 1.2.23+47 — Refund UI Guard और Admin Audit Logs

## इस revision में
1. Android customer order history में Refund बटन अब केवल delivered और paid order पर दिखता है, जब कोई refund request pending न हो और पहले refund मंजूर/पूरा न हुआ हो। Shop review button अलग से उपलब्ध रहता है।
2. Worker के सभी `/api/admin/*` mutation endpoints तथा Admin द्वारा उपयोग किए जाने वाले `saveFeeSettings`, `approveStaff`, `approveShop` routes पर सफल कार्रवाई के बाद immutable `admin_audit_logs` entry लिखी जाती है।
3. Audit entry में Admin UID, action route, target type/ID, method और timestamp रहता है। Customer personal details, bank reference/UTR और payment amounts audit record में कॉपी नहीं किए जाते।
4. Audit write best-effort है: audit storage में अस्थायी failure से सफल financial/admin operation को failed response नहीं दिया जाता, जिससे accidental retry/double-action का खतरा न बने। Worker logs में audit write error दर्ज होगा।
5. Firestore Rules में audit logs केवल Admin-readable और client write पूरी तरह बंद है। Admin Dashboard में नवीनतम 100 गतिविधियों का viewer जोड़ा गया है।

## Deployment
- Cloudflare Worker का नया `cloudflare-worker/worker.js` deploy करें।
- Firebase Console में नया `firestore.rules` publish करें।
- App का version `1.2.23+47` है; नया APK/AAB build करें।
- Deploy के बाद एक test Admin action करके Admin Dashboard > एडमिन गतिविधि लॉग में entry देखें।

## Validation
- Worker JavaScript syntax, website JavaScript syntax, JSON/XML, source assertions और ZIP integrity जाँचे गए।
- Flutter/Dart SDK उपलब्ध न होने के कारण `flutter analyze`, APK/AAB build और वास्तविक device test नहीं चले।
