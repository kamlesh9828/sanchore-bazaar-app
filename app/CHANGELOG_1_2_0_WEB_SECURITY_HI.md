# Sanchore Bazaar 1.2.0 — Website Security Update

- Firebase se aane wale product name, category, unit aur product ID ko website HTML me dikhane se pehle HTML-escape kiya.
- Product image ke liye valid HTTPS URL check kiya; unsafe URL ko image ke roop me render nahi kiya.
- Cart aur wishlist me product name aur ID ko bhi escape kiya.
- Isse kisi shop/product ke naam ya data ke madhyam se website me HTML/script inject hone ka risk kam hota hai.

## Validation

- Worker JavaScript syntax check pass.
- Website Firebase config aur inline JavaScript syntax check pass.
- Android JSON/XML aur release-signing safety checks pass.
- Flutter/Dart SDK is environment me available nahi tha; Flutter analyze, APK/AAB aur Flutter Web build run nahi kiya gaya.
- Firebase Rules emulator aur live Worker/API end-to-end test abhi nahi kiya gaya.
