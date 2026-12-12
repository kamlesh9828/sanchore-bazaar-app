# Sanchore Bazaar 1.2.1 — Website Cart/Wishlist Storage Safety

- वेबसाइट में खराब या अधूरे localStorage डेटा के कारण पूरा पेज रुकने की समस्या से बचाव।
- पुराने Cart डेटा में product ID और quantity की जाँच; quantity को 1–99 के बीच सामान्य किया जाता है।
- Wishlist डेटा में गलत entries हटाई जाती हैं और duplicate IDs हटाए जाते हैं।
- डिवाइस की storage भरने या बंद होने पर वेबसाइट को crash होने से बचाने के लिए save operation सुरक्षित किया।

यह बदलाव केवल वेबसाइट के स्थानीय Cart/Wishlist डेटा को संभालता है। ऑर्डर की कीमत, स्टॉक और भुगतान की अंतिम जाँच Worker पर ही रहती है।
