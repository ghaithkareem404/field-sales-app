import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';

/// End of day: the rep declares the cash handed over and counts what is left
/// on the van. Differences are recorded for the sales admin's settlement.
class EndDayScreen extends StatefulWidget {
  const EndDayScreen({super.key});

  @override
  State<EndDayScreen> createState() => _EndDayScreenState();
}

class _EndDayScreenState extends State<EndDayScreen> {
  final TextEditingController _cash = TextEditingController();
  final Map<String, int> _counted = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _cash.text = store.cashInHand.toString();
    for (final p in store.products) {
      _counted[p.id] = store.stockOf(p.id);
    }
  }

  @override
  void dispose() {
    _cash.dispose();
    super.dispose();
  }

  Future<void> _sync() async {
    setState(() => _busy = true);
    final ok = await store.sync();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      toast(context,
          'لا يوجد اتصال. لا يُغلق اليوم قبل رفع العمليات (أوقف محاكاة الانقطاع من شاشة المزامنة).');
    }
  }

  Future<void> _close() async {
    final delivered = parseInt(_cash.text);
    final result = store.closeDay(delivered, _counted);
    final shortItems = result.stockDiff.length;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('أُرسل اليوم للتسوية'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KV('النقد المتوقع', iqd(result.expectedCash)),
            KV('النقد المسلَّم', iqd(result.deliveredCash)),
            KV('فرق النقد', iqd(result.cashDiff),
                strong: true,
                valueColor: result.cashDiff == 0 ? kPrimaryDark : kWarn),
            if (store.isVan)
              KV('أصناف فيها فرق جرد', '$shortItems',
                  valueColor: shortItems == 0 ? kPrimaryDark : kWarn),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('تم')),
        ],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final pending = store.pendingCount;
        final expectedCash = store.cashInHand;
        final cashDiff = parseInt(_cash.text) - expectedCash;
        final cashSales = store.salesToday - store.creditToday;
        final van = store.isVan;
        return Scaffold(
          appBar: AppBar(title: const Text('إنهاء اليوم')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            children: [
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('النقد',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    if (van) ...[
                      KV('مبيعات اليوم', iqd(store.salesToday)),
                      KV('منها آجل', '- ${iqd(store.creditToday)}'),
                      KV('نقد المبيعات', iqd(cashSales)),
                    ] else
                      KV('طلبات اليوم',
                          '${store.ordersToday.length} · ${iqd(store.ordersTodayTotal)}'),
                    KV('تحصيل ديون', '+ ${iqd(store.collectedToday)}'),
                    const Divider(height: 18),
                    KV('النقد المتوقع', iqd(expectedCash), strong: true),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _cash,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'النقد المسلَّم لأمين الصندوق',
                        suffixText: 'د.ع',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    if (cashDiff != 0) ...[
                      const SizedBox(height: 8),
                      Notice(cashDiff < 0
                          ? 'نقص في النقد: ${iqd(-cashDiff)}'
                          : 'زيادة في النقد: ${iqd(cashDiff)}'),
                    ],
                  ],
                ),
              ),
              if (van) ...[
                const SizedBox(height: 12),
                const Text('جرد المتبقي في السيارة',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final p in store.products)
                  if (store.stockOf(p.id) > 0 || (_counted[p.id] ?? 0) > 0)
                    ProductQtyRow(
                      name: p.name,
                      detail: 'المتوقع: ${store.stockOf(p.id)} ${p.uom}',
                      note: (_counted[p.id] ?? 0) == store.stockOf(p.id)
                          ? null
                          : 'فرق: ${(_counted[p.id] ?? 0) - store.stockOf(p.id)}',
                      value: _counted[p.id] ?? 0,
                      max: 9999,
                      onChanged: (v) => setState(() => _counted[p.id] = v),
                    ),
                const SizedBox(height: 4),
                const Text(
                    'المتبقي يُرحَّل رصيداً افتتاحياً لليوم التالي (إعداد الشركة في هذه النسخة التجريبية).',
                    style: TextStyle(fontSize: 12, color: kMuted, height: 1.6)),
              ],
            ],
          ),
          bottomNavigationBar: BottomBar(
            children: [
              if (pending > 0) ...[
                Notice(
                    '$pending عملية لم تُرفع بعد. لا يُغلق اليوم قبل اكتمال المزامنة.'),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _busy ? null : _sync,
                  child: Text(_busy ? 'جارٍ الرفع' : 'مزامنة الآن'),
                ),
              ] else
                FilledButton(
                  onPressed: _close,
                  child: const Text('إغلاق اليوم وإرسال للتسوية'),
                ),
            ],
          ),
        );
      },
    );
  }
}
