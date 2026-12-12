# Sanchore Bazaar 1.4.0+51 — वर्तमान प्रोजेक्ट ऑडिट

## शामिल और source में मौजूद
- Flutter Android app में Customer, Shopkeeper, Delivery और Admin flows।
- Cloudflare Worker backend, Firestore Rules, payment/order/refund/stock logic, product approval/history, mapped service areas, settlements/reports और admin audit logs।
- Static storefront `website/` में Firebase catalog, login/OTP, cart, Worker checkout, Paytm/COD UI, My Orders, full-order refund request और order-linked support ticket।
- Static website की categories Flutter shopkeeper product form से aligned हैं। Website favorites signed-in account के `users/{uid}/favorites` subcollection से sync होते हैं।
- PWA manifest/icons/service worker/offline shell, FAQ/contact/legal pages, sitemap/robots, Cloudflare Pages redirects/headers।

## इस environment में किए गए source checks
- `bash scripts_check_project.sh` सफल: Worker syntax/logic/security regression tests, website inline JS syntax, JSON/XML/SEO, Pages/PWA files, app/Worker/website integration assertions।
- GitHub Actions workflow में Worker logic और CORS/OTP security regression tests जोड़े गए।
- ZIP integrity जाँची जाएगी अंतिम archive बनने के बाद।

## अभी verified नहीं है
- इस environment में Flutter/Dart SDK उपलब्ध नहीं है; `flutter analyze`, `flutter test`, Android APK/AAB और Flutter Web build नहीं किए गए।
- Cloudflare Pages/Worker या Firebase Console में deployment नहीं किया गया।
- Firebase Browser API key की live validity, Firebase Auth/Firestore runtime, ByteLabs OTP delivery, AdMob ad fill/SSV, Paytm staging/live transaction और GPS service-area end-to-end tests नहीं किए गए।
- Android Google Sign-In के लिए Firebase Console SHA-1/SHA-256 और सही OAuth config की जाँच अलग से जरूरी है।
- Android Maps API key placeholder को वास्तविक restricted key से बदलना होगा यदि native Google Maps screen उपयोग करनी हो।

## Website deployment
- Cloudflare Pages Root directory: `website`
- Build command: खाली
- Build output directory: `.`
- Preview पर clean routes, PWA install, Firebase catalog, favorites sync, checkout और order history जाँचें।
- Static storefront `website/` और Flutter Web build (`scripts_build_web.sh`) अलग deliverables हैं।

## अंतिम release gate
पहले `flutter pub get`, `flutter analyze`, APK build और device tests चलाएँ। फिर Firebase Rules, Cloudflare Worker, Cron, AdMob SSV, ByteLabs और Paytm staging checklist पूरी करें। सभी live checks के बिना इसे production verified न मानें।
