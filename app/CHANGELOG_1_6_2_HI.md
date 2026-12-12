# Sanchore Bazaar v1.6.2 — Admin सुरक्षा Regression Tests

## इस अपडेट में
- Admin दुकान प्रबंधन और Delivery Boy प्रबंधन के लिए अलग automated security regression test जोड़ा।
- जाँचता है कि दुकान जोड़ना/बदलना/बंद करना/Archive करना और Staff बंद/चालू करना केवल Admin role से हो।
- जाँचता है कि सभी Admin mutation routes audit wrapper से जुड़े रहें।
- जाँचता है कि दुकान Archive करने से पहले खुले ऑर्डर और unpaid settlements देखे जाएँ और पुराने रिकॉर्ड delete न हों।
- जाँचता है कि Delivery Boy को active assigned orders रहते deactivate न किया जा सके तथा Shopkeeper के open orders/settlements सुरक्षित रहें।
- Firestore Rules में Admin audit logs, shop writes और OTP के बाद Worker-only user profile creation की सुरक्षा के regression checks जोड़े।
- पूरा project test runner अब यह नया security test भी चलाता है।

## सत्यापन
- `node --check cloudflare-worker/worker.js` पास।
- `node scripts/test_worker_logic.mjs` पास।
- `node scripts/test_worker_security.mjs` पास।
- `node scripts/test_admin_management_security.mjs` पास।
- `bash scripts_check_project.sh` पास।
- Flutter/Dart SDK उपलब्ध नहीं था; APK/AAB build और `flutter analyze` नहीं चलाए गए।
- Cloudflare/Firebase live deployment या वास्तविक account/device tests नहीं किए गए।
