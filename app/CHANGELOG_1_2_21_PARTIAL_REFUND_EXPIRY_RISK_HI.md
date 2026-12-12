> **महत्वपूर्ण सुधार (बाद का निर्णय):** इस पुराने changelog में वर्णित item-wise/partial refund सुविधा अब हटाई जा रही है। वर्तमान नियम केवल पूरे ऑर्डर का refund है; ग्राहक किसी एक सामान/मात्रा का refund नहीं माँग सकता। नया अनुरोध Worker के जरिए atomically बनेगा, दुकानदार पूरे लौटे ऑर्डर की जाँच करेगा और Admin एक ही full-order refund मंजूर करेगा।

# Sanchore Bazaar 1.2.21+45 — आंशिक रिफंड, एक्सपायरी और ऑर्डर सुरक्षा

## इस revision में किए गए source बदलाव

1. ग्राहक अब डिलीवर और भुगतान-पुष्ट ऑर्डर में चुने हुए सामान और उसकी मात्रा के लिए रिफंड अनुरोध कर सकता है।
2. दुकानदार हर चुने हुए सामान की लौटाई गई मात्रा और हालत की जाँच दर्ज करता है। Admin approval से पहले Worker वास्तविक ऑर्डर आइटम, खरीदी गई मात्रा, पहले रिफंड की गई मात्रा और जाँच रिकॉर्ड दोबारा सत्यापित करता है।
3. रिफंड राशि ग्राहक द्वारा भेजी गई राशि पर भरोसा करके नहीं ली जाती। Worker ऑर्डर के price, coupon discount और wallet discount के अनुपात से लौटाए गए सामान की राशि निकालता है।
4. एक ही product quantity को दोबारा मंजूर नहीं किया जा सकता। अलग-अलग non-overlapping partial refunds स्वीकार किए जा सकते हैं; सभी आइटम की पूरी मात्रा लौटने पर ऑर्डर full-refund स्थिति में जाता है। Firestore updateTime compare-and-set concurrent approvals रोकता है।
5. Wallet points से मिली छूट का अनुपातिक हिस्सा ग्राहक के reward wallet में वापस जोड़ा जाता है और अलग reward ledger entry बनती है। प्रत्येक partial refund का अलग obligation और payment reference रहता है। भुगतान होने पर order/ledger में कुल रिफंड, भुगतान राशि और बाकी देनदारी अपडेट होती है। दुकानदार settlement अपने-आप कम नहीं होता; seller recovery Admin review में रहती है।
6. दुकानदार प्रोडक्ट में expiry date दर्ज/बदल सकता है। Expired product Worker checkout पर अस्वीकार करता है; website catalog expired product नहीं दिखाता। Shopkeeper और Admin reports में अगले 30 दिन/पहले से expired सामान का alert आता है।
7. Worker एक जैसे cart, address और payment method के rapid repeat order को 90 सेकंड के भीतर duplicate मानकर रोकता है और Admin के लिए `order_risk_events` audit record बनाता है। पहले से मौजूद COD cancellation restriction भी जारी है।
8. Website My Orders में item-wise return/refund request और order-linked support ticket भेजने की सुविधा जोड़ी गई है।
9. Admin financial report partial refund के अनुपात में commission/platform-fee reversal घटाकर शेष platform income दिखाती है।

## पहले से मौजूद सुविधाएँ जिन्हें आधार में सुरक्षित रखा गया

- COD collection और online payment status अलग-अलग रिपोर्ट होते हैं।
- UTR/payment reference duplicate रोकथाम और Admin bank-statement verification flow मौजूद है।
- Android में order tracking, complaints/support, low-stock report, delivery assignment और existing settlements/payouts सुरक्षित रखे गए हैं।

## सत्यापन और सीमाएँ

- ZIP integrity check पास।
- Cloudflare Worker JavaScript syntax check पास।
- Website inline JavaScript syntax check तथा Android JSON/XML और release-signing safety checks पास।
- इस environment में Flutter/Dart SDK उपलब्ध नहीं है; इसलिए `flutter analyze`, `flutter test`, Android APK/AAB build और real-device test नहीं हुए।
- Firebase Emulator/live Firestore, Cloudflare production Worker, Paytm, AdMob और वास्तविक बैंक स्टेटमेंट integration इस source archive से live-test नहीं किए गए।
- Partial refunds को production में लागू करने से पहले नई `firestore.rules` Firebase Console में publish करना और नया `cloudflare-worker/worker.js` deploy करना जरूरी है।
