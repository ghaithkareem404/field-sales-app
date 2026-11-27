import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';

/// On-screen preview of the invoice as it would print on a thermal printer.
class ReceiptScreen extends StatelessWidget {
  final Invoice invoice;
  const ReceiptScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    final c = store.customer(invoice.customerId);
    return Scaffold(
      appBar: AppBar(title: const Text('إيصال الفاتورة')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Panel(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('شركة تجريبية للتوزيع',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                const Text('فاتورة بيع',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: kMuted)),
                const Divider(height: 24),
                KV('رقم الفاتورة', invoice.no),
                KV('التاريخ',
                    '${invoice.time.day}/${invoice.time.month}/${invoice.time.year} ${hm(invoice.time)}'),
                KV('الزبون', c.name),
                const KV('المندوب',
                    '${AppStore.repName} · ${AppStore.vanCode}'),
                const Divider(height: 24),
                for (final l in invoice.lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(store.product(l.productId).name,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        KV(
                            l.free
                                ? '${l.qty} × مجاناً (عرض)'
                                : '${l.qty} × ${money(l.price)}',
                            iqd(l.total)),
                        if (l.discount > 0)
                          Text('يشمل خصم عرض ${iqd(l.discount)}',
                              style: const TextStyle(
                                  fontSize: 12, color: kGreenDark)),
                      ],
                    ),
                  ),
                const Divider(height: 24),
                KV('المجموع', iqd(invoice.subtotal)),
                if (invoice.discount > 0)
                  KV('الخصم', '- ${iqd(invoice.discount)}'),
                KV('الصافي', iqd(invoice.total), strong: true),
                KV('المدفوع نقداً', iqd(invoice.paid)),
                if (invoice.unpaid > 0)
                  KV('المتبقي آجلاً', iqd(invoice.unpaid), valueColor: kWarn),
                KV('رصيد الزبون الحالي', iqd(c.balance)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Notice(
              invoice.synced
                  ? 'رُفعت هذه الفاتورة إلى الخادم.'
                  : 'محفوظة على الهاتف وبانتظار المزامنة.',
              warn: !invoice.synced),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          OutlinedButton.icon(
            onPressed: () => toast(context,
                'الطباعة بالبلوتوث تُضاف في النسخة القادمة بعد اعتماد موديل الطابعة.'),
            icon: const Icon(Icons.print_outlined),
            label: const Text('طباعة'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('تم'),
          ),
        ],
      ),
    );
  }
}
