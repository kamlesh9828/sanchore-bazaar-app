# Sanchore Bazaar – Firebase Web और API Key सेटअप

Firebase Project: `sanchore-bazaar`

- Android package: `com.sanchorebazaar.app`
- Flutter Web App ID: `1:427408783867:web:f3d1ad4f2138573bbaf35e`
- Static Cloudflare Pages website source: `website/index.html`
- Flutter Web source: `web/index.html` + `lib/firebase_options.dart`

## API keys को अलग रखें

Google Cloud API key पर एक समय में केवल एक प्रकार की Application restriction लग सकती है। इसलिए Android, Browser और Cloudflare Worker के लिए एक ही key को Android restriction और Website referrer restriction दोनों के साथ इस्तेमाल न करें।

1. **Android Firebase key:** `android/app/google-services.json` के `current_key` में Android app की key रहे। Google Cloud restriction: Android apps, package `com.sanchorebazaar.app` और सही signing SHA-1.
2. **Browser Firebase key:** Static website के लिए `website/firebase-config.js` में `window.SB_FIREBASE_WEB_API_KEY` बदलें। Google Cloud restriction: Websites; allowed referrers में `https://sanchorebazaar.bg5.net/*`, `https://sanchore-bazaar.pages.dev/*` और `https://*.sanchore-bazaar.pages.dev/*` रखें। Firebase Authentication/Identity Toolkit सहित आवश्यक Firebase APIs को API allowlist में रखें।
3. **Flutter Web key:** Web build में `FIREBASE_WEB_API_KEY` define दें: `--dart-define=FIREBASE_WEB_API_KEY=...`. `scripts_build_web.sh` यह environment variable पढ़ता है।
4. **Cloudflare Worker key:** Worker का `FIREBASE_WEB_API_KEY` variable अलग रखें। Worker इसे server-side Identity Toolkit `accounts:lookup` के लिए इस्तेमाल करता है; इसे Android-restricted या website-referrer-restricted client key न रखें। API restriction में Identity Toolkit API सक्षम रखें।

Firebase API keys public client configuration होती हैं; असली सुरक्षा Firebase Authentication, Firestore Rules और Worker authorization से आती है। Service-account JSON, Paytm Merchant Key और ByteLabs mail key केवल Cloudflare Secrets में रहें।

## Firebase Authentication

Firebase Console → Authentication → Settings → Authorized domains में ये domains जोड़ें:

- `sanchorebazaar.bg5.net`
- `sanchore-bazaar.pages.dev`
- `89e48b6b.sanchore-bazaar.pages.dev` (यदि preview इस्तेमाल हो)

Email/Password और Google providers enabled हों। Apple Login इस प्रोजेक्ट में अभी बंद है।

## Build

- Flutter Web: `./scripts_build_web.sh`
- Android test APK: `./scripts_build_android_debug.sh`
- Source checks: `./scripts_check_project.sh`

Production Play Store release के लिए मालिक की release-signing keystore और अंतिम Firebase/Paytm/AdMob production verification अलग से जरूरी है।
