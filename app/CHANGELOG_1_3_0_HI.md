# Sanchore Bazaar 1.3.0+50 — ऐप और वेबसाइट एक साथ अपडेट

## वेबसाइट में बदलाव
1. वेबसाइट की श्रेणियाँ Android दुकानदार फॉर्म के वास्तविक हिंदी category keys से मिलाई गईं: फल, सब्ज़ियाँ, किराना, दूध एवं डेयरी, बेकरी, घरेलू सामान, पेय पदार्थ और अन्य।
2. Product cards, cart, order history, payment status और refund विवरण में हिंदी labels एकसमान किए गए।
3. वेबसाइट को installable PWA बनाया: manifest, app icons, service worker और सीमित offline shell जोड़ा। लाइव प्रोडक्ट, लॉगिन, checkout और order actions के लिए इंटरनेट जरूरी रहेगा।
4. Cloudflare Pages के लिए clean URL redirects, security headers, 404 और offline pages जोड़े।
5. Homepage पर Open Graph, Store structured data, icons, preconnect और SEO metadata जोड़ा। Sitemap में FAQ और Contact शामिल किए।
6. FAQ और Contact पेज जोड़े; फोन/ईमेल वही हैं जो मौजूदा वेबसाइट में पहले से दिए गए थे।
7. मोबाइल category layout, keyboard focus, active category indication, network status notice और PWA install prompt सुधारे।
8. Website cart अब Flutter app के `carts/{uid}/items` Firestore schema से sync होता है; customer के signed-in cart की quantity, product, shop और unit details shared रहती हैं। Guest cart login के समय merge होता है; checkout सफल होने के बाद local/cloud cart clear होता है।
9. Website wishlist अब Android app के `users/{uid}/favorites` subcollection से sync होती है; guest wishlist account login के समय merge होती है।
10. Static site package में OTP email logo asset जोड़ा और Worker CORS में वैकल्पिक Cloudflare domain `sanchorebazaar.eu.org` को भी allow किया; canonical hostname मौजूदा Pages hostname ही रखा।

## ऐप/बैकएंड संगतता
- Flutter app, Worker और Firestore schema सुरक्षित रखे गए।
- Worker और Firestore rules में कोई permissive access बदलाव नहीं किया गया।
- Website अब app में उपयोग की जाने वाली category keys और Hindi unit/order status labels के साथ aligned है।

## जाँच की सीमा
- Worker/website JavaScript syntax, JSON/XML, sitemap, manifest, Cloudflare Pages routing/header files और static integration assertions चलाए गए।
- Flutter SDK उपलब्ध न होने पर Flutter analyze, Android APK/AAB और Flutter Web build नहीं चलाए गए।
- Cloudflare Pages/Worker/Firebase पर live deployment, browser device testing और Paytm transaction test इस ZIP से नहीं किए गए।
