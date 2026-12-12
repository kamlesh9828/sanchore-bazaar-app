# Sanchore Bazaar 1.2.6+30 — वेबसाइट सुरक्षा सुधार

## इस अपडेट में
- वेबसाइट पर दुकानदार द्वारा सेव किया गया `productEmoji` अब HTML के रूप में render नहीं होगा; उसे text की तरह सुरक्षित किया जाएगा। इससे product listing, cart और wishlist में markup injection का रास्ता बंद होता है।
- Checkout modal खोलते समय दोहराई गई UI initialization हटाई गई।
- ऐप संस्करण 1.2.6+30 किया गया।

## जाँच
- वेबसाइट inline JavaScript syntax check।
- Worker JavaScript syntax check।
- Admin revenue source assertions।
- ZIP integrity check।

Flutter SDK और Firebase Emulator उपलब्ध नहीं हैं; Android build और live website/Firebase/payment integration test नहीं किए गए।
