# Sanchore Bazaar 1.2.25+49 — इकाई नामों का एकसमान हिंदी प्रदर्शन

## इस revision में
1. Android ग्राहक ऑर्डर, रिफंड अनुरोध, एक्सपायरी अलर्ट, कम-स्टॉक रिपोर्ट और Admin ऑर्डर निरीक्षण में इकाई नाम अब एक जैसे हिंदी लेबल में दिखेंगे।
2. पुरानी/हिंदी इकाई values (जैसे पीस, किलोग्राम, पैकेट, डिब्बा) भी सही हिंदी label में normalize होकर दिखेंगी।
3. वेबसाइट product cards और order refund विवरण में kg, gram, litre, ml, piece, pack, dozen, box, bottle और bundle के अनुकूल हिंदी labels दिखेंगे।
4. Worker के दस canonical product units और Hindi/English aliases के लिए automated regression tests जोड़े गए।
5. मौजूदा product storage keys, checkout quantities, Worker validation, refund, delivery और payment behavior नहीं बदले गए।

## सत्यापन
- Worker JavaScript syntax और polygon logic tests।
- Worker product-unit alias तथा allowlist regression tests।
- वेबसाइट inline JavaScript syntax, sitemap/XML और JSON checks।
- Project static assertions।
- Flutter SDK उपलब्ध न होने पर Flutter analyze/APK/AAB build और device test का दावा नहीं किया गया।
