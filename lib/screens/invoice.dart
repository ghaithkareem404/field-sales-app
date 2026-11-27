import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';
import 'receipt.dart';

/// Cash Van sale: sells only what is on the van, applies promotions,
/// then takes cash, partial or credit payment.
class InvoiceScreen extends StatefulWidget {
  final String customerId;
  const InvoiceScreen({super.key, required this.customerId});

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  final Map<String, int> _qty = {};
  final TextEditingController _paid = TextEditingController();
  int _discountPct = 0;
  int _payType = 0; // 0 cash, 1 partial, 2 credit

  @override
  void dispose() {
    _paid.dispose();
    super.dispose();
  }

  int _paidAmount(int total) {
    if (_payType == 0) return total;
    if (_payType == 2) return 0;
    final v = parseInt(_paid.text);
    return v > total ? total : v;
  }

  void _save() {
    final c = store.customer(widget.customerId);
    final k = store.calc(_qty, fromVan: true, discountPct: _discountPct);
    if (k.isEmpty) {
      toast(context, 'أضف صنفاً واحداً على الأقل.');
      return;
    }
    final paid = _paidAmount(k.total);
    final block = store.creditBlock(c, k.total - paid);
    if (block != null) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('لا يمكن إتمام البيع الآجل'),
          content: Text(block),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('حسناً')),
          ],
        ),
      );
      return;
    }
    final inv = store.saveInvoice(c, k, paid);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => ReceiptScreen(invoice: inv)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = store.customer(widget.customerId);
    final k = store.calc(_qty, fromVan: true, discountPct: _discountPct);
    final paid = _paidAmount(k.total);
    final unpaid = k.total - paid;
    final onVan = store.products.where((p) => store.stockOf(p.id) > 0).toList();
    final freeLines = k.lines.where((l) => l.free).toList();

    return Scaffold(
      appBar: AppBar(title: Text('بيع · ${c.name}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        children: [
          if (onVan.isEmpty)
            const Notice(
                'لا يوجد مخزون في السيارة. استلم الحمولة من الشاشة الرئيسية أولاً.'),
          for (final p in onVan)
            ProductQtyRow(
              name: p.name,
              detail: '${iqd(p.price)} · بالسيارة ${store.stockOf(p.id)}',
              note: store.promosFor(p.id).isEmpty
                  ? null
                  : store.promosFor(p.id).first.name,
              value: _qty[p.id] ?? 0,
              max: store.stockOf(p.id),
              onChanged: (v) => setState(() => _qty[p.id] = v),
            ),
          if (freeLines.isNotEmpty) ...[
            const SizedBox(height: 4),
            for (final l in freeLines)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Notice(
                    'بضاعة مجانية: ${l.qty} × ${store.product(l.productId).name}',
                    warn: false),
              ),
          ],
          const SizedBox(height: 8),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('خصم المندوب',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                const Text('الحد الأقصى المسموح لك ${AppStore.maxDiscountPct}%',
                    style: TextStyle(fontSize: 12, color: kMuted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var pct = 0; pct <= AppStore.maxDiscountPct; pct++)
                      ChoiceChip(
                        label: Text(pct == 0 ? 'بلا خصم' : '$pct%'),
                        selected: _discountPct == pct,
                        onSelected: (_) => setState(() => _discountPct = pct),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('طريقة الدفع',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment<int>(value: 0, label: Text('نقدي')),
                      ButtonSegment<int>(value: 1, label: Text('جزئي')),
                      ButtonSegment<int>(value: 2, label: Text('آجل')),
                    ],
                    selected: {_payType},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) =>
                        setState(() => _payType = s.first),
                  ),
                ),
                if (_payType == 1) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: _paid,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'المبلغ المستلم نقداً',
                      suffixText: 'د.ع',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
                const SizedBox(height: 8),
                KV('رصيد الزبون الحالي', iqd(c.balance)),
                KV('حد الائتمان',
                    c.creditLimit == 0 ? 'نقدي فقط' : iqd(c.creditLimit)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          KV('المجموع', iqd(k.subtotal)),
          if (k.promoDiscount > 0) KV('خصم العروض', '- ${iqd(k.promoDiscount)}'),
          if (k.manualDiscount > 0)
            KV('خصم المندوب', '- ${iqd(k.manualDiscount)}'),
          KV('الصافي', iqd(k.total), strong: true),
          if (unpaid > 0)
            KV('يُسجَّل آجلاً على الزبون', iqd(unpaid), valueColor: kWarn),
          const SizedBox(height: 8),
          FilledButton(
              onPressed: _save, child: const Text('حفظ الفاتورة وعرض الإيصال')),
        ],
      ),
    );
  }
}
