# Sanchore Bazaar 1.2.7+31 — Worker Firestore Pagination

## इस अपडेट में
- Worker का Firestore collection reader अब `nextPageToken` से अगले पेज पढ़ता है; पहले केवल पहला पेज (अधिकतम 1,000 रिकॉर्ड) पढ़ा जाता था।
- Delivery assignment और active-order checks में पहले पेज के बाद छूट जाने वाले रिकॉर्ड का जोखिम कम किया गया।
- एक Worker invocation में अधिकतम 10 पेज पढ़े जाएँगे। इससे बड़ी collection पर अधूरा डेटा चुपचाप लौटाने के बजाय स्पष्ट error मिलेगा।
- ऐप संस्करण 1.2.7+31 किया गया।

## जाँच
- Worker JavaScript syntax check।
- Pagination source-level assertions।
- वेबसाइट inline JavaScript syntax check।
- ZIP integrity check।

Live Firestore pagination test, Firebase Emulator और Flutter/Android build इस वातावरण में उपलब्ध नहीं हैं।
