# Sanchore Bazaar 1.6.0 – बदलाव

## Admin का पूरा दुकान प्रबंधन
- Admin Panel में सभी दुकानों की लाइव सूची, मालिक, मोबाइल, पता, श्रेणी, प्रोडक्ट और ऑर्डर इतिहास।
- Admin स्वीकृत Shopkeeper User ID के साथ नई दुकान जोड़ सकता है।
- दुकान का नाम, श्रेणी, पता और मोबाइल अपडेट कर सकता है।
- दुकान को अस्थायी रूप से बंद/फिर चालू कर सकता है।
- हटाने की जगह सुरक्षित Archive: पुराने ऑर्डर/वित्तीय रिकॉर्ड बने रहते हैं। सक्रिय ऑर्डर या बाकी shopkeeper settlement होने पर Archive रोक दिया जाता है।
- सभी Admin बदलाव Worker के Admin-role check और audit log से गुजरते हैं।

## Delivery Boy का प्रबंधन
- Admin Panel में सभी Delivery Boy खाते, मंजूरी/सक्रिय स्थिति, online availability, आखिरी GPS अपडेट, GPS coordinates और assigned/active order count।
- Admin delivery account deactivate/reactivate कर सकता है।
- किसी Delivery Boy के पास सक्रिय ऑर्डर हों तो deactivate रोक दिया जाता है; पहले Admin को ऑर्डर reassignment करना होगा।
- Delivery Boy को केवल अपने assigned orders और अपने payout विवरण ही दिखते हैं; कंपनी के कुल भुगतान/मार्जिन/बैंक विवरण नहीं।

## सुरक्षा और सीमाएँ
- Shop और staff mutations Worker endpoints से होते हैं; Firestore Rules में खुले writes नहीं जोड़े गए।
- Demo shop seed/delete सुविधा बनी हुई है।
- Archive दुकान का hard delete नहीं करता, ताकि ऐतिहासिक ऑर्डर और हिसाब सुरक्षित रहें।
- Flutter SDK उपलब्ध न होने के कारण इस पैकेज के लिए Flutter analyze/APK/AAB build नहीं चलाया गया।
