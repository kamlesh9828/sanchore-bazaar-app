# Sanchore Bazaar 1.2.21+45 — Full-order Refund और Emoji-only Catalog सुधार

## इस source update में किए गए बदलाव

1. ग्राहक अब किसी एक सामान या उसकी मात्रा का refund नहीं माँग सकता। Android और Website दोनों में केवल पूरे ऑर्डर का refund अनुरोध दिखता है।
2. Refund request अब सीधे Firestore client write से नहीं बनता। Android और Website `/api/requestRefund` Worker endpoint का उपयोग करते हैं।
3. Worker delivered + paid order, customer ownership, reason, order items और पहले से लंबित/मंजूर refund की जाँच करता है। Request create और order pending-lock एक Firestore commit में updateTime precondition के साथ लिखे जाते हैं।
4. Firestore Rules में refundRequests के client create/update/delete बंद किए गए हैं; read केवल संबंधित customer/shopkeeper और Admin को मिलता है।
5. Shopkeeper को पूरे ऑर्डर की वापसी प्राप्त होने और उसकी स्थिति (sealed/opened/damaged) की पुष्टि करनी होती है। उसके बाद Admin ही पूरा refund मंजूर/अस्वीकार करता है।
6. Admin approval पर पूरे customerTotal की refund obligation, ledger reversal और eligible redeemed wallet points की पूरी वापसी लिखी जाती है। Duplicate approval रोकने के लिए order और refund request updateTime guards बने रहते हैं।
7. Product catalog में product photos बंद की गई हैं। Android product editor, Flutter catalog, Website catalog और Worker product save path अब केवल emoji/visual representation का उपयोग करते हैं। Ad creatives की फोटो सुविधा इससे अलग और बरकरार है।
8. पुराने 1.2.21 changelog में वर्णित partial-return implementation historical record के रूप में रखा गया है, लेकिन ऊपर का full-order-only नियम उसे supersede करता है।

## जाँच

- `node --check cloudflare-worker/worker.js` सफल।
- Website inline JavaScript `node --check` सफल।
- Android JSON/XML और release-signing safety checks सफल।
- Static project checks में full-order refund, Worker-only refund writes, wallet restoration, expiry checkout guard और duplicate order guard पास।
- इस environment में Flutter/Dart SDK उपलब्ध नहीं है; इसलिए `flutter analyze`, APK/AAB build और real-device tests नहीं चल सके।
- Cloudflare deploy, Firestore Rules publish, Paytm staging, AdMob SSV, Firebase live test और ByteLabs OTP delivery इस source archive से live-verify नहीं हुए।

## Deploy note

इस update के बाद Cloudflare Worker `cloudflare-worker/worker.js` deploy करें और Firebase Console में `firestore.rules` publish करें। दोनों एक साथ deploy होने चाहिए ताकि नए full-order refund request flow पर client direct writes बंद होने से पहले Worker endpoint उपलब्ध हो।
