import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'collect.dart';
import 'customers.dart';
import 'invoice.dart';
import 'pre_order.dart';
import 'returns.dart';

class CustomerScreen extends StatelessWidget {
  final String customerId;
  const CustomerScreen({super.key, required this.customerId});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _noSale(BuildContext context, Customer c) async {
    const reasons = ['المحل مغلق', 'لديه مخزون كافٍ', 'لا يملك نقداً', 'سبب آخر'];
    final reason = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('سبب إغلاق الزيارة بلا بيع',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            for (final r in reasons)
              ListTile(title: Text(r), onTap: () => Navigator.pop(ctx, r)),
          ],
        ),
      ),
    );
    if (reason == null) return;
    store.noSale(c, reason);
    if (context.mounted) {
      toast(context, 'سُجّلت الزيارة بلا بيع.');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final c = store.customer(customerId);
        final look = visitLook(c);
        final cashOnly = c.creditLimit == 0;
        final available = c.creditLimit - c.balance;
        final myInvoices =
            store.invoices.where((i) => i.customerId == c.id).toList();
        final myOrders =
            store.orders.where((o) => o.customerId == c.id).toList();
        final cashMode = store.mode == 0;

        final sellButton = FilledButton.icon(
          onPressed: () {
            if (!store.dayOpen) {
              toast(context, 'ابدأ اليوم من الشاشة الرئيسية أولاً.');
              return;
            }
            _open(context, InvoiceScreen(customerId: c.id));
          },
          icon: const Icon(Icons.point_of_sale),
          label: const Text('بيع مباشر من السيارة'),
        );
        final orderButton = FilledButton.icon(
          onPressed: () => _open(context, PreOrderScreen(customerId: c.id)),
          icon: const Icon(Icons.assignment_outlined),
          label: const Text('طلب مسبق'),
        );

        return Scaffold(
          appBar: AppBar(title: Text(c.name)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(c.area,
                              style: const TextStyle(
                                  fontSize: 13, color: kMuted)),
                        ),
                        Pill(look.text, bg: look.bg, fg: look.fg),
                      ],
                    ),
                    const SizedBox(height: 8),
                    KV('الرصيد المستحق', iqd(c.balance),
                        strong: true,
                        valueColor: c.balance > 0 ? kWarn : kInk),
                    KV('حد الائتمان',
                        cashOnly ? 'نقدي فقط' : iqd(c.creditLimit)),
                    if (!cashOnly)
                      KV('المتاح للبيع الآجل',
                          iqd(available < 0 ? 0 : available)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (cashMode) sellButton else orderButton,
              const SizedBox(height: 10),
              if (cashMode)
                OutlinedButton.icon(
                  onPressed: () =>
                      _open(context, PreOrderScreen(customerId: c.id)),
                  icon: const Icon(Icons.assignment_outlined),
                  label: const Text('طلب مسبق'),
                )
              else
                OutlinedButton.icon(
                  onPressed: () {
                    if (!store.dayOpen) {
                      toast(context, 'ابدأ اليوم من الشاشة الرئيسية أولاً.');
                      return;
                    }
                    _open(context, InvoiceScreen(customerId: c.id));
                  },
                  icon: const Icon(Icons.point_of_sale),
                  label: const Text('بيع مباشر من السيارة'),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: c.balance > 0
                          ? () =>
                              _open(context, CollectScreen(customerId: c.id))
                          : null,
                      child: const Text('تحصيل دين'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        if (!store.dayOpen) {
                          toast(context,
                              'ابدأ اليوم من الشاشة الرئيسية أولاً.');
                          return;
                        }
                        _open(context, ReturnScreen(customerId: c.id));
                      },
                      child: const Text('مرتجع'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => _noSale(context, c),
                child: const Text('إغلاق الزيارة بلا بيع'),
              ),
              if (myInvoices.isNotEmpty || myOrders.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text('مستندات اليوم لهذا الزبون',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final i in myInvoices)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Panel(
                      child: KV('فاتورة ${i.no} · ${hm(i.time)}', iqd(i.total)),
                    ),
                  ),
                for (final o in myOrders)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Panel(
                      child: KV('طلب ${o.no} · ${hm(o.time)}', iqd(o.total)),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}
