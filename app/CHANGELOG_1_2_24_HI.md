# Sanchore Bazaar 1.2.24+48 — Product Unit Dropdown और SEO Canonical

## इस revision में
1. मूल 1.2.23+47 प्रोजेक्ट को आधार रखा गया है; पुराने patch के पूरे Flutter/Worker files से overwrite नहीं किया गया।
2. Shopkeeper product form में category dropdown जोड़ा गया; पुराने/custom category value को edit करते समय सूची में सुरक्षित रखा जाता है।
3. Product unit dropdown में kg, gram, litre, ml, piece, pack, dozen, box, bottle और bundle विकल्प जोड़े गए।
4. Cloudflare Worker validation/normalization और UI unit labels को नए unit विकल्पों के अनुरूप अपडेट किया गया।
5. Website policy pages के canonical URLs extensionless किए गए; homepage policy links और sitemap भी उन्हीं canonical URLs पर अपडेट किए गए। Original .html files बरकरार हैं।
6. Existing emoji-only catalog, product approval queue, refund guard, admin audit logs और Worker integration को मूल source से सुरक्षित रखा गया।

## Validation सीमा
- ZIP integrity, Worker JavaScript syntax और Worker polygon logic test चलाए गए।
- Website inline JavaScript syntax check किया गया।
- Flutter/Dart SDK उपलब्ध नहीं था; `flutter analyze`, APK/AAB build और real-device test नहीं किए गए।
- Cloudflare/Firebase/Pages deployment और live checkout/payment tests नहीं किए गए।
