# Version 1.2.20+44 — एक ऑर्डर पर दोहरा रिफंड रोकथाम

- एक ऑर्डर पर दूसरा रिफंड मंजूर नहीं होगा, भले ही अलग-अलग refund request IDs बनाए गए हों।
- Admin approval और refund obligation के साथ उसी Firestore commit में order पर refund lock लिखा जाता है।
- Order updateTime compare-and-set guard concurrent approval attempts में दोहरे रिफंड को रोकता है।
- रिफंड भुगतान पूरा होने पर order और platform ledger दोनों में `refundStatus=paid`, समय और payment reference अपडेट होते हैं।
- ग्राहक ऐप में पहले से मंजूर/प्रोसेस रिफंड वाले ऑर्डर पर नया अनुरोध भेजने से पहले रोक और स्पष्ट संदेश।
- यह full-order refund flow है; partial-item refund अभी शामिल नहीं है।
