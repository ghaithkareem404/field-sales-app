import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';
import 'receipt.dart';

/// Everything recorded today: invoices, receipts and returns.
class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
      );

  Widget _row(String title, String subtitle, String amount, bool synced,
      {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: kBorder),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(synced ? Icons.cloud_done_outlined : Icons.schedule,
                    size: 20, color: synced ? kPrimary : kWarn),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: const TextStyle(fontSize: 12, color: kMuted)),
                    ],
                  ),
                ),
                Text(amount,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final empty = store.myInvoices.isEmpty &&
            store.myPayments.isEmpty &&
            store.myReturns.isEmpty;
        return Scaffold(
          appBar: AppBar(title: const Text('مستندات اليوم')),
          body: empty
              ? const Center(
                  child: Text('لا توجد مستندات اليوم بعد.',
                      style: TextStyle(color: kMuted)),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  children: [
                    Panel(
                      child: Column(
                        children: [
                          KV('مبيعات اليوم', iqd(store.salesToday)),
                          KV('منها آجل', iqd(store.creditToday)),
                          KV('تحصيل ديون', iqd(store.collectedToday)),
                          KV('النقد بالعهدة', iqd(store.cashInHand),
                              strong: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (store.myInvoices.isNotEmpty) _title('الفواتير'),
                    for (final i in store.myInvoices.reversed)
                      _row(
                        store.customer(i.customerId).name,
                        '${i.no} · ${hm(i.time)}',
                        iqd(i.total),
                        i.synced,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => ReceiptScreen(invoice: i)),
                        ),
                      ),
                    if (store.myPayments.isNotEmpty) _title('سندات القبض'),
                    for (final p in store.myPayments.reversed)
                      _row(store.customer(p.customerId).name,
                          '${p.no} · ${hm(p.time)}', iqd(p.amount), p.synced),
                    if (store.myReturns.isNotEmpty) _title('المرتجعات'),
                    for (final r in store.myReturns.reversed)
                      _row(
                          store.customer(r.customerId).name,
                          '${r.no} · ${hm(r.time)} · ${r.damaged ? 'تالف' : 'سليم'}',
                          iqd(r.total),
                          r.synced),
                  ],
                ),
        );
      },
    );
  }
}
