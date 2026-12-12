# Sanchore Bazaar Login Update

## बदलाव
- ग्राहक Email/Password registration में ईमेल OTP भेजना और सत्यापित करना जरूरी है।
- Forgot Password के लिए Firebase `sendPasswordResetEmail` ही email भेजता है।
- Google sign-in वेबसाइट पर Firebase popup और Android पर native Google Sign-In से चलता है। Apple Login अभी बंद है।
- Google से पहली बार login करने पर नाम और 10 अंकों का मोबाइल लेकर Cloudflare Worker के सुरक्षित `/api/registerCustomerProfile` से profile बनती है।
- Worker profile creation और staff application में password provider के लिए OTP document की जाँच करता है; Google provider के लिए Firebase-verified email स्वीकार करता है। OTP endpoints केवल send/status/verify के लिए public हैं; profile writes authenticated Worker routes से होते हैं।
- Firestore security rules बदले नहीं गए।

## Firebase Console में आवश्यक सेटअप
1. Authentication → Sign-in method → Google को Enable करें।
2. Apple Login इस release में disabled है; इसे चालू करने के लिए अलग Apple Developer configuration और स्पष्ट feature update चाहिए।
3. Authentication → Settings → Authorized domains में `sanchorebazaar.bg5.net` और `sanchore-bazaar.firebaseapp.com` मौजूद रखें।
4. Cloudflare Worker में अलग server-side `FIREBASE_WEB_API_KEY` configure करें; इसे Browser या Android key से साझा न करें।
5. Android Google sign-in के लिए Firebase Android app में SHA-1 और SHA-256 fingerprints जोड़कर नया `google-services.json` डाउनलोड करें।
6. Website deploy करने पर `website/index.html` को Pages की deployed root `index.html` के रूप में रखें।
7. Worker deploy करें: `cloudflare-worker/worker.js`।

## ध्यान दें
- Existing Firebase UID और existing Firestore profiles जस के तस रहते हैं। Google account तभी पुराने खाते से जुड़ता है जब Firebase Auth provider linking/एक ही email के account linking की अनुमति देता है; अलग provider से duplicate UID अपने-आप merge नहीं होते।
- इस environment में Flutter SDK उपलब्ध नहीं था, इसलिए APK build / `flutter analyze` नहीं चलाया गया। Firebase Console provider setup और Cloudflare deployment अभी करना बाकी है।
