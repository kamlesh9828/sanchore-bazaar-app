# Sanchore Bazaar 1.2.14+38 — Bank Payment Reconciliation

- दुकानदार settlement और delivery payout mark-paid कार्रवाई के साथ अलग bank_payment_reconciliations रिकॉर्ड atomic batch में बनाया जाता है।
- एक ही UTR/payment reference को दो payout records में इस्तेमाल नहीं किया जा सकता।
- भुगतान राशि संबंधित settlement/earning रिकॉर्ड से ली जाती है; अमान्य या शून्य राशि पर भुगतान दर्ज नहीं होता।
- रिकॉर्ड की स्थिति `admin_entered_unverified` रहती है और `bankStatementVerified=false` रखा जाता है।
- केवल UTR डालने से बैंक में वास्तविक भुगतान होने का दावा नहीं किया जाता; बैंक स्टेटमेंट से Admin की पुष्टि अलग चरण है।

## जाँच सीमा
Worker JavaScript syntax और source-level checks किए जाने हैं। Flutter build, Firebase Emulator और live bank/Worker integration परीक्षण इस पैकेज में उपलब्ध नहीं हैं।
