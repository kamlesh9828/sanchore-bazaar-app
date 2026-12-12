# Sanchore Bazaar 1.2.17+41 — Admin Financial Dashboard

- Admin dashboard में पुष्ट प्लेटफॉर्म कमाई (कमीशन + प्लेटफॉर्म फीस) दिखाई जाती है।
- दुकानदार भुगतान बाकी/हो चुका और डिलीवरी भुगतान बाकी/हो चुका अलग दिखता है।
- बैंक पुष्टि की प्रतीक्षा वाले payout की संख्या दिखाई जाती है।
- ग्राहक रिफंड बाकी और भुगतान हो चुके रिफंड अलग दिखते हैं।
- ये रकम `platform_ledger`, `shopkeeper_settlements`, `delivery_earnings` और `refund_obligations` के रिकॉर्ड से निकाली जाती हैं; केवल ऑर्डर की स्थिति को भुगतान का प्रमाण नहीं माना जाता।

सीमाएँ: रिपोर्ट अभी संबंधित Firestore collections के सभी रिकॉर्ड पढ़ती है; बड़े डेटा पर pagination/aggregation की जरूरत होगी। Flutter/Dart build और Firebase Emulator/live integration इस environment में उपलब्ध नहीं हैं।
