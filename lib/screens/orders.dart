import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';
import 'warehouse.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final list = store.orders.reversed.toList();
        return Scaffold(
          appBar: AppBar(title: const Text('طلباتي المسبقة')),
          body: list.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                        'لا توجد طلبات بعد. افتح زبوناً من خط السير واختر "طلب مسبق".',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: kMuted, height: 1.6)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final o = list[i];
                    final pending =
                        o.status == 'pending' || o.status == 'approved';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Panel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                      store.customer(o.customerId).name,
                                      style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600)),
                                ),
                                Pill(orderStatusLabel(o.status),
                                    bg: pending ? kWarnBg : kCreamBg,
                                    fg: pending ? kWarn : kPrimaryDark),
                              ],
                            ),
                            const SizedBox(height: 6),
                            KV('${o.no} · ${hm(o.time)}', iqd(o.total)),
                            KV('التسليم', o.delivery),
                            if (o.status == 'delivered')
                              KV('المستلم عند التسليم',
                                  iqd(o.paidOnDelivery)),
                            KV('المزامنة',
                                o.synced ? 'مرفوع' : 'بانتظار الرفع'),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
