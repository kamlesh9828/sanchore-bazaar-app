import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportService {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;
  String get uid => auth.currentUser?.uid ?? (throw Exception('कृपया पहले लॉगिन करें।'));

  Future<Map<String, dynamic>> shopSummary({DateTime? from, DateTime? to}) async {
    final shop = await db.collection('shops').where('ownerId', isEqualTo: uid).get();
    final shopIds = shop.docs.map((d) => d.id).toSet();
    if (shopIds.isEmpty) {
      return {'orders': 0, 'sales': 0.0, 'grossSales': 0.0, 'refundedSales': 0.0, 'refundAmountTotal': 0.0,
        'refundedOrders': 0, 'delivered': 0, 'netSettlement': 0.0,
        'pendingSettlement': 0.0, 'paidSettlement': 0.0};
    }

    int count = 0, delivered = 0, refundedOrders = 0;
    double grossSales = 0, refundedSales = 0, refundAmountTotal = 0;
    final deliveredOrderIds = <String>{};
    for (final id in shopIds) {
      Query<Map<String, dynamic>> q = db.collection('orders').where('shopId', isEqualTo: id);
      if (from != null) q = q.where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from));
      if (to != null) q = q.where('createdAt', isLessThan: Timestamp.fromDate(to));
      final snap = await q.get();
      for (final d in snap.docs) {
        count++;
        final data = d.data();
        if (data['status'] == 'delivered') {
          delivered++;
          deliveredOrderIds.add(d.id);
          final amount = data['subtotal'] ?? data['totalAmount'] ?? data['total'] ?? 0;
          if (amount is num) grossSales += amount.toDouble();
        }
      }
    }

    // Settlements are readable by the owning shopkeeper and are order-keyed.
    // Refund approval flags are mirrored there by the trusted Worker.
    Query<Map<String, dynamic>> settlementQuery = db.collection('shopkeeper_settlements')
        .where('shopkeeperId', isEqualTo: uid);
    if (from != null) settlementQuery = settlementQuery.where(
        'createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from));
    if (to != null) settlementQuery = settlementQuery.where(
        'createdAt', isLessThan: Timestamp.fromDate(to));
    final settlements = await settlementQuery.get();
    final settlementByOrder = {for (final d in settlements.docs) d.id: d.data()};

    for (final orderId in deliveredOrderIds) {
      final settlement = settlementByOrder[orderId];
      if (settlement == null) continue; // Legacy order without a settlement record.
      final refundStatus = (settlement['refundStatus'] ?? '').toString();
      final isRefunded = settlement['refundApproved'] == true ||
          ['due', 'paid', 'full_due'].contains(refundStatus);
      if (isRefunded) {
        refundedOrders++;
        // Full-order refund subtracts the returned merchandise value.
        final returnedMerchandise = settlement['refundMerchandiseAmount'];
        final orderAmount = settlement['subtotal'];
        if (returnedMerchandise is num) {
          refundedSales += returnedMerchandise.toDouble();
        } else if (settlement['refundApproved'] == true && orderAmount is num) {
          refundedSales += orderAmount.toDouble(); // Legacy full-refund record.
        }
        final refund = settlement['refundTotalAmount'] ?? settlement['refundAmount'];
        if (refund is num) refundAmountTotal += refund.toDouble();
      }
    }

    double netSettlement = 0, pendingSettlement = 0, paidSettlement = 0;
    for (final doc in settlements.docs) {
      final data = doc.data();
      final amount = (data['netAmount'] as num? ?? 0).toDouble();
      netSettlement += amount;
      if (data['paid'] == true || data['status'] == 'paid') {
        paidSettlement += amount;
      } else {
        pendingSettlement += amount;
      }
    }
    final netSales = (grossSales - refundedSales).clamp(0, double.infinity).toDouble();
    return {
      'orders': count,
      'delivered': delivered,
      'sales': netSales,
      'grossSales': grossSales,
      'refundedSales': refundedSales,
      'refundAmountTotal': refundAmountTotal,
      'refundedOrders': refundedOrders,
      'netSettlement': netSettlement,
      'pendingSettlement': pendingSettlement,
      'paidSettlement': paidSettlement,
    };
  }

  Future<Map<String, dynamic>> adminSummary() async {
    final profile = await db.collection('users').doc(uid).get();
    if (profile.data()?['role'] != 'admin' || profile.data()?['approved'] != true) {
      throw Exception('Admin permission required');
    }
    final results = await Future.wait([
      db.collection('orders').get(), db.collection('shops').get(),
      db.collection('users').where('approved', isEqualTo: false).get(),
      db.collection('complaints').where('status', isEqualTo: 'open').get(),
      db.collection('platform_ledger').get(),
      db.collection('shopkeeper_settlements').get(),
      db.collection('delivery_earnings').get(),
      db.collection('refund_obligations').get(),
    ]);
    double sumAmount(Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
        String field, bool Function(Map<String, dynamic>) include) {
      var total = 0.0;
      for (final doc in docs) {
        final data = doc.data();
        if (!include(data)) continue;
        final value = data[field];
        if (value is num && value.isFinite && value > 0) total += value.toDouble();
      }
      return total;
    }
    final platformLedger = results[4].docs;
    var confirmedPlatformRevenue = 0.0;
    for (final doc in platformLedger) {
      final x = doc.data();
      if (x['paymentStatus'] != 'paid') continue;
      final commission = (x['commissionAmount'] as num? ?? 0).toDouble();
      final platformFee = (x['platformFee'] as num? ?? 0).toDouble();
      final reversedCommission = (x['refundCommissionAmount'] as num? ?? 0).toDouble();
      final reversedPlatformFee = (x['refundPlatformFeeAmount'] as num? ?? 0).toDouble();
      confirmedPlatformRevenue += (commission - reversedCommission).clamp(0, double.infinity).toDouble();
      confirmedPlatformRevenue += (platformFee - reversedPlatformFee).clamp(0, double.infinity).toDouble();
    }
    final shopSettlements = results[5].docs;
    final deliveryEarnings = results[6].docs;
    final refundObligations = results[7].docs;
    final payoutPaid = (Map<String, dynamic> x) => x['paid'] == true || x['status'] == 'paid';
    final payoutDue = (Map<String, dynamic> x) => !payoutPaid(x);
    return {
      'orders': results[0].size, 'shops': results[1].size,
      'pendingApprovals': results[2].size, 'openComplaints': results[3].size,
      'confirmedPlatformRevenue': confirmedPlatformRevenue,
      'shopSettlementDue': sumAmount(shopSettlements, 'netAmount', payoutDue),
      'shopSettlementPaid': sumAmount(shopSettlements, 'netAmount', payoutPaid),
      'deliveryPayoutDue': sumAmount(deliveryEarnings, 'amount', payoutDue),
      'deliveryPayoutPaid': sumAmount(deliveryEarnings, 'amount', payoutPaid),
      'bankVerificationPending': shopSettlements.where((d) => d.data()['status'] == 'pending_bank_verification').length +
          deliveryEarnings.where((d) => d.data()['status'] == 'pending_bank_verification').length,
      'refundDue': sumAmount(refundObligations, 'amount', (x) => x['status'] == 'due'),
      'refundPaid': sumAmount(refundObligations, 'amount', (x) => x['status'] == 'paid'),
    };
  }
}
