import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'worker_api.dart';

class RefundService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;
  String get uid => auth.currentUser?.uid ?? (throw Exception('कृपया पहले लॉगिन करें।'));

  Future<String> requestRefund({required String orderId, required String reason, required String reasonType, required bool packageOpened}) async {
    if (reason.trim().length < 3) throw Exception('रिफंड का कारण कम-से-कम 3 अक्षर लिखें।');
    final result = await WorkerApi.post('/api/requestRefund', {
      'orderId': orderId,
      'reason': reason.trim(),
      'reasonType': reasonType,
      'packageOpened': packageOpened,
    });
    return (result['requestId'] ?? '').toString();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> myRefundRequests() => db.collection('refundRequests')
      .where('customerId', isEqualTo: uid).orderBy('createdAt', descending: true).snapshots();

  Future<void> confirmFullOrderReturn({required String requestId, required bool receivedAllItems, required String condition, required String note}) async {
    await WorkerApi.post('/api/shopkeeper/confirmRefundReturn', {
      'requestId': requestId, 'receivedAllItems': receivedAllItems,
      'condition': condition, 'inspectionNote': note.trim(),
    });
  }

  Future<void> reviewRefund({required String requestId, required bool approve,
      String? adminNote}) async {
    await WorkerApi.post('/api/admin/reviewRefund', {
      'requestId': requestId,
      'approve': approve,
      'adminNote': adminNote ?? '',
    });
  }
}
