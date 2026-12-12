# Sanchore Bazaar 1.2.9+33 — Refund हिसाब सुधार

- Admin द्वारा पूरा Refund मंजूर होने पर संबंधित `platform_ledger` रिकॉर्ड में Refund की रकम और स्थिति दर्ज होगी।
- Refund मंजूर होते ही उस ऑर्डर का कमीशन और प्लेटफ़ॉर्म शुल्क Admin की वास्तविक कमाई से हटेगा।
- Refund भुगतान दर्ज करते समय obligation, refund request और platform ledger में भुगतान स्थिति/संदर्भ अपडेट होगा।
- केवल `due` Refund obligation को paid किया जा सकेगा; अन्य स्थितियों को दोबारा paid करने से रोका गया है।
- Admin कमाई स्क्रीन में मंजूर Refund, बाकी Refund और भुगतान किए Refund अलग दिखेंगे।

जाँच: Worker JavaScript syntax और source-level assertions सफल। Flutter SDK उपलब्ध न होने के कारण Flutter analyze/build तथा Firebase Emulator/live payment परीक्षण नहीं किए गए।
