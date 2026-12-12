SANCHORE BAZAAR — ALL-IN-ONE SOURCE PACKAGE

इस ZIP में पूरा integrated source एक ही जगह है:
- Flutter Android/Web source: lib/, android/, ios/, web/, pubspec.yaml
- Website source: website/index.html
- Cloudflare Worker: cloudflare-worker/worker.js और wrangler.toml
- Firebase setup: firebase.json और firestore.rules
- OTP, AdMob SSV, Paytm, setup और project notes
- FIREBASE_RULES_AUDIT_HI.md: Firestore rules का source audit
- PROJECT_INTEGRATION_STATUS_HI.md: integration status और बाकी live checks

महत्वपूर्ण:
1. यह source package है; APK/AAB build इसमें सफल होने का दावा नहीं है। इस environment में Flutter/Dart SDK उपलब्ध नहीं था।
2. Worker source का Node syntax check पास हुआ है। इसका मतलब Cloudflare पर deploy होना या secrets सही होना नहीं है।
3. Firebase Rules ZIP में हैं, लेकिन Firebase Console में publish नहीं किए गए हैं।
4. ByteLabs OTP, Cloudflare secrets, AdMob SSV और Paytm staging/production का live test account access और वास्तविक credentials के बिना नहीं हुआ है।
5. किसी भी API key, password, merchant secret या service-account JSON को ZIP/chat में paste न करें। इन्हें संबंधित dashboard में Secret के रूप में रखें।

Cloudflare Worker deployment files इसी ZIP के cloudflare-worker/ folder में हैं। अलग Worker ZIP की जरूरत नहीं है।


25-11-2026 LOGIN / MOBILE DUPLICATE FIX
- Website aur Flutter Web source mein Firebase API key aligned hai; exact Web app key ko Firebase Console se confirm karna abhi bhi zaroori hai.
- Cloudflare Worker mein /api/checkRegistrationPhone endpoint joda gaya hai.
- Customer, shopkeeper aur delivery registration mein duplicate mobile number rokne ke liye atomic phone_claims + users write hai.
- Purane users.phone records ko bhi registration se pehle check kiya jata hai.
- Firestore Rules ab user ko direct apna phone badalne nahi dete; isse uniqueness bypass nahi hoti.
- Firebase Auth email-already-in-use email duplicate ko rokta hai; disposable email aur email OTP checks barkarar hain.

DEPLOY KE BAAD CLOUDFLARE MEIN ZAROORI UPDATE
1. Firebase Console > Project settings > Your apps > Web app > SDK setup/configuration mein Web app ki exact apiKey dekhein.
2. Usi Web apiKey ko website/index.html aur lib/firebase_options.dart mein rakhein. Android google-services.json ka current_key tabhi use karein jab Firebase Web app config mein bhi wahi key ho aur API-key restrictions website domain ko allow karti hon.
3. Cloudflare Worker > Settings > Variables mein Production FIREBASE_WEB_API_KEY ko usi confirmed Web apiKey se update karein. ZIP badalne se Cloudflare ki runtime variable khud update nahi hoti.
4. Cloudflare Worker ko deploy karein aur website folder ko Cloudflare Pages par dobara deploy karein. Dono deploy ek hi source version se hone chahiye.
5. Google Cloud Console mein Firebase project ke liye Identity Toolkit API enabled honi chahiye. API key par website domain ke HTTP referrer restrictions bhi sahi hon.

ERROR KA MATLAB
- Firebase ka auth/api-key-not-valid: Website/Flutter config ki apiKey galat project ki, disabled, ya API restrictions se blocked ho sakti hai. Ye Cloudflare Worker ka Login required error nahi hai.
- Worker ka Login required: Protected Worker endpoint ko Authorization: Bearer <Firebase ID token> header nahi mila. Aksar iska matlab website ka purana Pages build ya purana Worker live hai, ya token generate/attach nahi hua. Is package mein website token ko force-refresh karke bhejti hai aur 401 par alag Hindi message dikhati hai.
- /health par serviceAccountConfigured/webApiKeyConfigured true aana sirf variables ki maujoodgi batata hai; values valid hone ka proof nahi hai.

IMPORTANT: BYTELABS_MAIL_KEY, OTP_HASH_SECRET aur FIREBASE_SERVICE_ACCOUNT_JSON ko secret hi rakhein. Inki value chat ya ZIP mein na bhejein.
