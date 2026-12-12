# Sanchore Bazaar 1.2.15+39 — बैंक भुगतान सत्यापन

- UTR दर्ज करने के बाद दुकानदार settlement और delivery payout तुरंत Paid नहीं होंगे।
- रिकॉर्ड `pending_bank_verification` रहेगा और `paid=false` रहेगा।
- नया Admin Worker endpoint बैंक स्टेटमेंट की राशि और UTR का मिलान करता है।
- राशि, payout रिकॉर्ड और UTR मेल खाने पर ही दोनों रिकॉर्ड atomic Firestore commit में Paid/verified होंगे।
- गलत राशि, दोबारा सत्यापन, बदला हुआ payout रिकॉर्ड या पहले इस्तेमाल UTR अस्वीकार होगा।
- Admin को bank reconciliation collection का read access दिया गया; direct client writes बंद हैं।

जाँच: Worker syntax तथा source-level assertions। Flutter build, Firebase Emulator और live bank statement integration परीक्षण शेष हैं।
