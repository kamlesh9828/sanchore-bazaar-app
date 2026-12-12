# Sanchore Bazaar 1.2.4+28 — Shopkeeper और Delivery सुधार

## इस अपडेट में
- Shopkeeper द्वारा हिंदी में लिखी इकाइयाँ (नग, पीस, किलो, ग्राम, लीटर, मिलीलीटर, पैक/पैकेट) अब Worker पर सही मानक इकाई में बदलेंगी। इससे नया सामान जोड़ते, सामान बदलते और स्टॉक अपडेट करते समय इकाई के कारण अनुरोध अस्वीकार होने की समस्या ठीक होती है।
- Delivery व्यक्ति ऑफलाइन हो जाने के बाद पुराना/देरी से आया GPS heartbeat उसकी लोकेशन फिर अपडेट नहीं कर सकेगा।
- ऐप संस्करण 1.2.4+28 किया गया।

## जाँच
- Worker JavaScript syntax check.
- हिंदी/अंग्रेज़ी इकाई aliases के source-level assertions.
- Offline delivery presence guard source-level assertion.
- ZIP integrity check.

Flutter SDK और Firebase Emulator इस वातावरण में उपलब्ध नहीं हैं; इसलिए Android build और live Firebase/Worker integration test नहीं किए गए।
