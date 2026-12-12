# Sanchore Bazaar 1.2.8+32 — Firestore Rules सुरक्षा

## इस अपडेट में
- शिकायत बनाते समय केवल तय fields स्वीकार होंगे; status हमेशा `open` होना जरूरी है।
- सहायता टिकट में userId, subject, message और timestamps की जाँच होगी; ग्राहक ticket को सीधे resolved नहीं बना सकेगा।
- Review में केवल तय fields स्वीकार होंगे; rating, comment और createdAt का validation जोड़ा गया।
- Admin के अलावा इन रिकॉर्ड्स को बदलने/मिटाने की अनुमति नहीं बदली गई।

## जाँच की सीमा
- Rules source का static review किया गया है।
- Firebase Emulator उपलब्ध नहीं होने के कारण Rules Emulator tests और live Firebase verification नहीं किए गए।
- इस ZIP को लेने के बाद Firestore Rules को Firebase Console में अंत में deploy करना होगा; अभी कोई console बदलाव नहीं किया गया।
