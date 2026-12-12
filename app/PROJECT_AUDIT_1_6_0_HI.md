# Project audit – 1.6.0

इस अपडेट में Admin shop management और Delivery Boy workforce management जोड़े गए हैं। Worker endpoints में admin role validation है और mutation routes `auditedAdminAction` के माध्यम से audit log लिखते हैं। Shop archive से पहले orders तथा `shopkeeper_settlements` की जाँच होती है। Delivery staff deactivate करने से पहले open assigned orders की जाँच होती है। Firestore Rules में shops/users/orders की Admin read access पहले से उपलब्ध थी; कोई broad write permission नहीं जोड़ी गई।

## सत्यापन
- `node --check cloudflare-worker/worker.js`
- `bash scripts_check_project.sh`
- ZIP integrity check (`zipfile.testzip`)

Flutter/Dart SDK उपलब्ध नहीं था, इसलिए `flutter analyze`, Android APK/AAB build और device testing नहीं किए गए। Firebase/Cloudflare पर live deployment या वास्तविक खाते/ऑर्डर के साथ integration test भी नहीं किया गया।

## Deployment से पहले जरूरी बातें
- नया Worker deploy करें।
- Firestore Rules बदलने की जरूरत इस बदलाव में नहीं है।
- Admin account में approved=true और active!=false होना चाहिए।
- दुकान जोड़ते समय मालिक का वास्तविक Shopkeeper User ID देना होगा।
- Delivery Boy deactivate करने से पहले active orders Admin assignment screen से दूसरे rider को दें।
