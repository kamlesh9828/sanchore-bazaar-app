# Sanchore Bazaar 1.4.0+51 — सुरक्षा regression checks और release validation

## इस अपडेट में
1. Android ऐप, Static Website, Cloudflare Worker और Firestore Rules को Version 1.3 के एकीकृत प्रोजेक्ट से आगे बढ़ाया गया; कोई feature folder हटाया नहीं गया।
2. Worker के लिए नया `scripts/test_worker_security.mjs` जोड़ा: production और वैकल्पिक domain allowlist, Cloudflare Pages preview origin, untrusted origin rejection, CORS response header और wildcard CORS निषेध जाँचे जाते हैं।
3. उसी test में registration OTP के per-IP limit, per-email limit, resend cooldown और गलत OTP attempt cap की regression assertions जोड़ी गईं।
4. `scripts_check_project.sh` अब Worker logic के साथ security regression test भी चलाता है।
5. GitHub Actions workflow में भी दोनों Worker regression test चलेंगे, ताकि push और pull request पर ये जाँचें स्वतः हों।
6. Website service-worker cache version बदला गया ताकि नया deploy पुराने cached shell से न खुले।
7. Android package version `1.4.0+51` किया गया।

## चलाए गए checks
- `node --check cloudflare-worker/worker.js`
- `node scripts/test_worker_logic.mjs`
- `node scripts/test_worker_security.mjs`
- `node --check website/firebase-config.js` और `website/sw.js`
- `bash scripts_check_project.sh`
- JSON/XML, SEO, PWA, website inline JavaScript, Firestore/Worker/app integration और release-signing safety assertions।

## सीमा
यह automated source-level validation है। Flutter/Dart SDK इस environment में उपलब्ध नहीं है; इसलिए `flutter analyze`, APK/AAB build और Flutter Web build नहीं किए गए। Firebase/Cloudflare live deployment, OTP email delivery, Paytm, AdMob और physical-device end-to-end checks अभी बाकी हैं।
