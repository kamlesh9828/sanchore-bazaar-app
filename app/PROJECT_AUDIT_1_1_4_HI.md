# Sanchore Bazaar — Source Audit & Fixes (1.1.4 / 1.1.5)

## इस अपडेट में किए गए वास्तविक बदलाव

1. Cloudflare Worker में OTP ईमेल भेजने पर ByteLabs की ओर से non-success response आने पर OTP रिकॉर्ड हटाने का best-effort cleanup जोड़ा गया। इससे ऐसा OTP चरण नहीं दिखेगा जिसका ईमेल भेजा ही नहीं गया। Cleanup रिकॉर्ड के hash और Firestore updateTime की जाँच करता है, ताकि उसी दौरान आया नया OTP न हटे।
2. Flutter Web अब चुपचाप Android-restricted Firebase API key का fallback इस्तेमाल नहीं करेगा। Browser key न मिलने पर Web configuration को unconfigured माना जाएगा।
3. `scripts_build_web.sh` अब अलग `FIREBASE_WEB_API_KEY` के बिना Web build शुरू नहीं करेगा।
4. App version `1.1.4+18` किया गया।

## Source checks

- Cloudflare Worker JavaScript syntax: PASS (`node --check`).
- Website Firebase config JavaScript syntax: PASS.
- Website inline JavaScript syntax: PASS.
- Android `google-services.json`: valid JSON.
- Android Manifest: valid XML.
- ZIP integrity: checked after packaging.

## अभी इस वातावरण में सत्यापित नहीं हो सका

- Flutter/Dart SDK उपलब्ध नहीं था; इसलिए `flutter analyze`, `flutter test`, Android APK build और Flutter Web build नहीं चलाए जा सके।
- Firebase/Cloudflare/ByteLabs live credentials और production data access उपलब्ध नहीं हैं; इसलिए live OTP email, Google login, order/payment, AdMob SSV और cron execution का end-to-end test नहीं हुआ।

## अकाउंट में जरूरी बाहरी सेटअप

- `website/firebase-config.js` में सही Browser Firebase API key चाहिए। Archive में पुरानी public key value रखी है; उसे नए Browser key से बदलना होगा यदि वह Android-restricted key है।
- Cloudflare Worker का `FIREBASE_WEB_API_KEY` अलग server-side key होना चाहिए; Browser referrer restriction वाली key यहाँ न रखें। इसे Firebase Authentication / Identity Toolkit API तक सीमित करें।
- Worker के `FIREBASE_SERVICE_ACCOUNT_JSON`, `BYTELABS_MAIL_KEY`, `BYTELABS_FROM_EMAIL`, `OTP_HASH_SECRET` और Paytm secrets केवल Cloudflare में configure रहें।
- Firebase Console में नवीनतम Firestore Rules publish हों और Android SHA-1/SHA-256 तथा Google OAuth config सही हों।
- Paytm health configuration अभी source archive से prove नहीं की जा सकती; Worker health endpoint पहले `paytmConfigured:false` दिखा चुका था।

## महत्वपूर्ण

यह audited source update है, signed release APK नहीं। Flutter SDK और account-side secrets उपलब्ध हुए बिना APK build या production integration को सफल घोषित नहीं किया जा सकता।


## अतिरिक्त सुरक्षा सुधार (1.1.5)

1. Android Release build से Debug signing हटाई गई। अब केवल मालिक की निजी `android/key.properties` और keystore मिलने पर ही Release signing config सक्रिय होगी; अन्यथा release unsigned रहेगी।
2. `android/key.properties.example` नमूना दिया गया और निजी signing config / keystore को `.gitignore` में रखा गया।
3. `scripts_build_android_release.sh` जोड़ा गया; keystore configuration के बिना यह build को रोककर स्पष्ट संदेश देगा।
4. GitHub Actions अब Browser Firebase API key secret न होने पर Flutter Web build को skip करेगा। खाली API key वाला अनुपयोगी Web artifact upload नहीं होगा।

इन Gradle बदलावों का वास्तविक Android build अभी Flutter/Gradle SDK के बिना verify नहीं किया जा सका।
