# Sanchore Bazaar — Source Integration Status

यह source package नवीनतम Google Sign-In प्रोजेक्ट पर आधारित है। बीच में Build नहीं किया गया है; पहले source integration पूरा रखा गया है।

## इस source package में मौजूद/जोड़े गए काम
- Cloudflare Worker source `cloudflare-worker/worker.js` शामिल है; `wrangler.toml` इसी फ़ाइल को deploy करता है।
- Email/password ग्राहक और staff registration में 6-अंकों का email OTP भेजना और verify करना Flutter flow में जुड़ा है। Worker वही Firebase email, OTP status, expiry और consumed status जाँचता है।
- Temporary/disposable email domains की server-side रोक, 5 मिनट OTP validity, 60 सेकंड resend cooldown, 15 मिनट में अधिकतम 5 sends और 5 गलत OTP attempts की सीमा है।
- Google sign-in native Android flow बना हुआ है; Google account के लिए अलग app OTP नहीं माँगा जाता। Apple Login बंद है।
- Reward wallet में ग्राहक द्वारा शुरू किया जाने वाला rewarded video button है। Worker AdMob SSV signature, ad unit, one-use reward session और transaction ID सत्यापित करके ही 1 point देता है। 100 points = ₹1.
- OpenStreetMap ही इस्तेमाल होता है; Google Maps API/Billing dependency नहीं जोड़ी गई।
- Website email/password signup में OTP verification flow है।
- Website cart checkout अब Worker `/api/createOrder` से multi-shop order बनाता है; COD और Paytm दोनों विकल्प हैं। Paytm initiate और server-side verify flow भी जोड़ा गया है। Delivery area, stock और payment validation Worker करता है।
- Website Paytm hosted checkout से लौटने वाले verify signal पर `/api/paytm/verify` कॉल करती है; संदेश का origin Worker host से मिलाया जाता है।
- Dart में उपयोग किए गए 67 स्थिर `/api/...` routes की तुलना Worker dispatch से की गई; कोई missing route नहीं मिला।
- Android में guest browsing चालू है; ग्राहक बिना login दुकान/सामान देख सकता है, लेकिन cart/order के लिए login जरूरी है। Website public catalog browsing रखती है और checkout पर login मांगती है।
- नए products और price/details changes के लिए Admin approval queue तथा immutable `product_history` जोड़ी गई; stock changes, purchases, order reservation/restoration भी history में दर्ज होते हैं।
- Admin delivery areas में State/District/City/Town + PIN, map polygon और GPS radius एक साथ लागू होते हैं; Worker checkout पर server-side polygon + radius check करता है।
- Website legal pages पर canonical/meta descriptions/Open Graph tags, sitemap.xml और robots.txt जोड़े गए; refund/shipping policy को वर्तमान नियमों से मिलाया गया।

## Source validation
- Cloudflare Worker JavaScript: `node --check` सफल।
- Website inline JavaScript: `node --check` सफल।
- Flutter/Dart SDK इस environment में उपलब्ध नहीं था; इसलिए `flutter analyze`, APK build और device test नहीं हुए।

## बाहरी खाते में अभी भी जरूरी live setup / verification
ये source ZIP से अपने-आप नहीं हो सकते:
- Cloudflare पर Worker deploy करना और Firebase, ByteLabs, OTP, AdMob तथा Paytm Variables/Secrets की मौजूदगी जाँचना। कोई secret इस ZIP में नहीं रखा गया है।
- Firebase Console में इस ZIP के `firestore.rules` publish करना।
- AdMob Console में SSV callback URL verify/save करना और असली rewarded completion callback जाँचना।
- ByteLabs sender/API credentials से असली email OTP delivery जाँचना।
- Paytm merchant credentials के साथ staging payment और callback/verify test करना।
- Website hosting पर `website/index.html` को deploy करके browser में checkout और popup flow जाँचना।
- Android पर Google login, OTP, rewarded video, location, COD और Paytm को वास्तविक device पर जाँचना।

**नोट:** Source-side integration तैयार की गई है, लेकिन बाहरी खाते की deployment और वास्तविक device/payment tests के बिना इसे live-production verified नहीं कहा जा सकता।
## v1.6.3+56 Auth/session update
- Customer registration now keeps the newly created Firebase session, rechecks the Firestore customer profile, and navigates directly to Customer Home.
- Email login and password reset normalize email casing; inactive accounts are blocked in email and Google login.
- Admin Direct Login remains excluded.
- Static auth contract checks are part of `scripts_check_project.sh`.
- Firebase Console key restrictions, password-reset email delivery/link configuration, live Worker deployment, and real-device authentication remain external checks.
