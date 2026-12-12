# Sanchore Bazaar 1.2.23+47 — Refund UI Guard

## सुधार
- Android customer order history में Refund बटन अब केवल delivered और paid order पर दिखता है, जब refund request लंबित न हो और पहले Refund मंजूर/पूरा न हुआ हो।
- Refund मंजूर होने के बाद backend order flags (`refundApproved`, `refundFullyCompleted`, `refundTotalAmount`) के आधार पर UI दोबारा Refund request भेजने का विकल्प नहीं दिखाती। Backend की duplicate-refund सुरक्षा यथावत है।
- Shop review button Refund pending/approved होने पर भी उपलब्ध रहता है; Refund बटन छिपाने से review सुविधा नहीं हटती।

## Validation
- Project source checks, Worker JavaScript syntax, website JavaScript syntax, JSON/XML और ZIP integrity जाँचे गए।
- Flutter/Dart SDK उपलब्ध न होने के कारण Flutter analyzer/APK build नहीं चलाया गया।
