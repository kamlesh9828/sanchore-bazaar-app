# Sanchore Bazaar v1.6.3+56 — अंतिम Live Deployment और Device Test

यह checklist उन कामों के लिए है जिन्हें source ZIP अकेले पूरा नहीं कर सकता, क्योंकि इनके लिए मालिक के Firebase/Cloudflare खाते, वास्तविक email inbox और Android device की जरूरत है। कोई secret या signing key ZIP में न डालें।

## 1. Firebase Console
1. Firebase project `sanchore-bazaar` खोलें।
2. Authentication → Sign-in method में Email/Password और Google providers enabled रखें।
3. Authentication → Settings → Authorized domains में इस्तेमाल होने वाले सभी वास्तविक domains जोड़ें; कम-से-कम `sanchorebazaar.bg5.net` और यदि DNS/hosting live है तो `sanchorebazaar.eu.org`।
4. Authentication → Templates → Password reset में sender, reply-to, app name और reset action URL जाँचें। Firebase का नया reset link ही इस्तेमाल करें; हर reset link एक बार इस्तेमाल होने के बाद दोबारा valid नहीं रहता।
5. Project Settings में Android package `com.sanchorebazaar.app` और Web app config इसी project के हों। Android SHA-1/SHA-256 fingerprints Google Sign-In के लिए सही हों।
6. Firestore Rules को `firestore.rules` से review करके इसी project में deploy करें। Production data पर deploy से पहले backup लें।

## 2. Cloudflare Worker
1. Worker `sanchore-bazaar-api` के environment variables/secrets में `FIREBASE_PROJECT_ID`, `FIREBASE_WEB_API_KEY`, `FIREBASE_SERVICE_ACCOUNT_JSON` सही project के हों।
2. Worker source `cloudflare-worker/worker.js` review करें और production environment में deploy करें।
3. `/health` endpoint से service availability जाँचें; secrets response/log में न आने दें।
4. Worker CORS allowlist में केवल वास्तविक production website origins रखें।

## 3. वास्तविक ईमेल/OTP परीक्षण
- नया ग्राहक: OTP प्राप्त → verify → profile save → सीधे Customer Home।
- वही email दोबारा: duplicate account रोकना चाहिए।
- गलत/expired OTP: स्पष्ट error; account/profile अधूरा न बने।
- Forgot Password: Inbox और Spam दोनों जाँचें; नया reset link खोलें और password बदलें। उसी link को दूसरी बार खोलने पर Firebase उसे expired/used बता सकता है।
- Google Login: Google authentication सफल होने के बाद ही missing profile details माँगे।

## 4. Role और business-flow परीक्षण
- Customer, Shopkeeper, Delivery और Admin के लिए अलग-अलग test accounts रखें।
- Admin: UID/role/approved/active verification; Admin Direct Login नहीं।
- Pending Shop और Pending Staff: list load, approve और reject।
- Customer order → COD/payment → shop fulfilment → delivery assignment → delivered।
- Cancellation/refund/return, settlement, delivery payout और audit log को test records से जाँचें।
- वास्तविक भुगतान/वापसी से पहले test mode या छोटे नियंत्रित test का उपयोग करें।

## 5. Android और Web build
1. Flutter stable SDK install करके `flutter pub get` चलाएँ।
2. `flutter analyze` और project script `bash scripts_check_project.sh` चलाएँ।
3. `flutter build appbundle --release` और `flutter build web --release` चलाएँ।
4. Release signing के लिए अपनी निजी `android/key.properties` और keystore स्थानीय रूप से रखें; इन्हें ZIP, Git या chat में साझा न करें।
5. Android फोन पर OTP, Google Sign-In, forgot password, app restart/session, logout/account switching और notification permission जाँचें।
6. Website पर Chrome/Safari mobile और desktop में login, cart sync, checkout, support/refund forms और offline/PWA व्यवहार जाँचें।

## स्थिति
Source-level project tests इस package में चलाए गए। Firebase/Cloudflare deployment, वास्तविक inbox delivery, Android APK/AAB build, Flutter Web build और physical-device tests इस environment से execute नहीं हुए हैं। इनका PASS दावा तभी करें जब ऊपर के steps वास्तव में पूरे हों।
