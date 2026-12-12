
import 'package:cloud_firestore/cloud_firestore.dart';

class AnalyticsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> getDashboardStats() async {
    final orders = await _db.collection('orders').get();
    final shops = await _db.collection('shops').get();
    final users = await _db.collection('users').get();
    final products = await _db.collection('products').get();
    // The order ledger is the payment source of truth; order status alone does not
    // prove that COD/online payment was collected or that a refund was not approved.
    final ledger = await _db.collection('platform_ledger').get();
    final ledgerByOrder = {for (final doc in ledger.docs) doc.id: doc.data()};

    double revenue = 0;
    double customerCollections = 0;
    double platformCommission = 0;
    int delivered = 0;
    int pending = 0;

    for (final order in orders.docs) {
      final data = order.data();
      final status = data['status'];

      if (status == 'delivered') {
        delivered++;
        // Count financial totals only after confirmed collection and only when
        // the full-refund workflow has not reversed this order's platform income.
        final entry = ledgerByOrder[order.id];
        final isCollected = entry?['paymentStatus'] == 'paid';
        final isRefunded = entry?['refundApproved'] == true ||
            entry?['refundStatus'] == 'due' || entry?['refundStatus'] == 'paid';
        if (entry != null && isCollected && !isRefunded) {
          revenue += (data['subtotal'] as num? ?? 0).toDouble();
          customerCollections += (entry['customerTotal'] as num? ??
              data['customerTotal'] as num? ?? 0).toDouble();
          platformCommission += (entry['commissionAmount'] as num? ??
              data['commissionAmount'] as num? ?? 0).toDouble();
        }
      } else if (status == 'placed' || status == 'accepted') {
        pending++;
      }
    }

    return {
      'totalOrders': orders.size,
      'deliveredOrders': delivered,
      'pendingOrders': pending,
      'totalRevenue': revenue,
      'customerCollections': customerCollections,
      'platformCommission': platformCommission,
      'totalShops': shops.size,
      'totalUsers': users.size,
      'totalProducts': products.size,
    };
  }
}
