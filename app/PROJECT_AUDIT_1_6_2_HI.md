# Project Audit — v1.6.2

यह maintenance/security release है। v1.6.1 के features को हटाए बिना Admin shop management, Delivery Boy workforce management, OTP profile creation और Firestore write boundaries के regression checks जोड़े गए हैं।

## Automated checks
- Worker syntax and logic tests.
- CORS allowlist और OTP abuse limits.
- Admin shop/delivery endpoint role enforcement और audit route wrapping.
- Shop archive में active orders/unpaid settlements guard.
- Staff deactivation में delivery orders/shopkeeper obligations guard.
- Firestore Admin audit immutability, Worker-only shop writes और Worker-only user profile creation.
- Website, PWA, SEO, OTP placeholder, product units, refund/wallet and demo-shop checks.

## सीमाएँ
Flutter/Dart SDK न होने से Flutter analyze/build/device test नहीं हुए। Live Cloudflare Worker, Firebase Rules, ByteLabs email delivery, AdMob SSV और Paytm staging/production का परीक्षण account access के बिना नहीं किया गया।
