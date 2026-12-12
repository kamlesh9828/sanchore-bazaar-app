# Sanchore Bazaar 1.2.2 — Website Cart Quantity Limit

- वेबसाइट के हर Add to Cart रास्ते पर quantity को 1–99 तक सीमित किया।
- Cart के `+` बटन को 99 पर disabled किया और event handler में भी सीमा लागू की।
- Wishlist से Add to Cart बटन भी अब सही ढंग से काम करता है।
- Save करते समय Cart और Wishlist डेटा दोबारा normalize होता है।
- Worker पर मौजूद प्रति product 1–99 quantity validation जस की तस रखी गई है।

यह बदलाव वेबसाइट UI और local Cart/Wishlist तक सीमित है। Live Worker/Firestore/Paytm परीक्षण नहीं किया गया।
