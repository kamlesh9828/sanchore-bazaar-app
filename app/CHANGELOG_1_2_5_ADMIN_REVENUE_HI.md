# Sanchore Bazaar 1.2.5+29 — Admin कमाई रिपोर्ट सुधार

## इस अपडेट में
- बिना भुगतान-पुष्टि वाले डिलीवर ऑर्डर का कमीशन और प्लेटफ़ॉर्म शुल्क अब वास्तविक कमाई में नहीं जोड़ा जाएगा।
- ऐसे ऑर्डर की ग्राहक भुगतान राशि अलग से “ऑर्डर भुगतान की पुष्टि बाकी” में दिखाई जाएगी।
- कमीशन और प्लेटफ़ॉर्म शुल्क केवल `paymentStatus = paid` वाले ledger रिकॉर्ड से गिने जाएँगे।
- ऐप संस्करण 1.2.5+29 किया गया।

## जाँच
- Admin Revenue स्क्रीन के source-level assertions।
- Worker JavaScript syntax check।
- ZIP integrity check।

Flutter SDK और Firebase Emulator उपलब्ध नहीं हैं; Android build और live payment/Firebase integration test नहीं किए गए।
