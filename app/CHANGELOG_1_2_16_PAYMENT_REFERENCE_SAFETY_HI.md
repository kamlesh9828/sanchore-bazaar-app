# Sanchore Bazaar 1.2.16+40 — Payment Reference Safety

## इस अपडेट में
- COD collection, customer refund और shopkeeper/delivery payout में एक ही UTR/payment reference दोबारा इस्तेमाल नहीं हो सकेगा।
- `payment_reference_claims` में reference claim और संबंधित payment status एक ही Firestore commit में लिखे जाते हैं; concurrent duplicate attempt में भी unique document creation रोकता है।
- Refund payment दर्ज करने से पहले refund amount की वैधता जाँची जाती है।
- COD भुगतान दर्ज करते समय order amount रिकॉर्ड होता है और duplicate payment reference reject होता है।
- Admin payout सूची में `pending_bank_verification` रिकॉर्ड पर दोबारा भुगतान बटन नहीं दिखता; बैंक पुष्टि बाकी का संकेत दिखता है।

## सुरक्षा/सीमाएँ
- Bank verification अभी Admin द्वारा बैंक स्टेटमेंट देखकर amount manually भरने पर आधारित है; बैंक API या statement file import नहीं है।
- पुराने भुगतान जिनके लिए `payment_reference_claims` नहीं बना था, वे नए unique-claim index में स्वतः backfill नहीं होते। पुराने UTR का audit अलग से करना होगा।
- Flutter/Dart SDK इस environment में उपलब्ध न होने के कारण Flutter build/format नहीं चलाया गया। Firebase Emulator और live Worker integration भी नहीं चलाए गए।
