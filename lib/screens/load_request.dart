import 'package:flutter/material.dart';

import '../store.dart';
import '../ui.dart';
import 'load.dart';

/// Cash van only: the rep asks the warehouse for stock, follows the request
/// while it is being prepared, then receives it.
class LoadRequestScreen extends StatefulWidget {
  const LoadRequestScreen({super.key});

  @override
  State<LoadRequestScreen> createState() => _LoadRequestScreenState();
}

class _LoadRequestScreenState extends State<LoadRequestScreen> {
  final Map<String, int> _qty = {};

  @override
  void initState() {
    super.initState();
    _qty.addAll(store.suggestedLoad());
  }

  void _send() {
    final error = store.requestLoad(_qty);
    if (error != null) {
      toast(context, error);
      return;
    }
    toast(context, 'أُرسل الطلب إلى المخزن.');
  }

  Future<void> _cancel() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إلغاء طلب التحميل؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('رجوع')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('إلغاء الطلب')),
        ],
      ),
    );
    if (ok == true) store.cancelLoadRequest();
  }

  Widget _newRequest() {
    var units = 0;
    for (final v in _qty.values) {
      units += v;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('طلب بضاعة من المخزن')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        children: [
          Notice(
              'الكميات المقترحة تكمل حمولة السيارة المعتادة. عدّلها بحسب خط اليوم.',
              warn: false),
          const SizedBox(height: 12),
          for (final p in store.products)
            ProductQtyRow(
              name: p.name,
              detail:
                  'بالسيارة ${store.stockOf(p.id)} · بالمخزن ${store.whStock[p.id] ?? 0}',
              value: _qty[p.id] ?? 0,
              max: store.whStock[p.id] ?? 0,
              onChanged: (v) => setState(() => _qty[p.id] = v),
            ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          KV('إجمالي الطلب', '$units وحدة', strong: true),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _send,
            icon: const Icon(Icons.send),
            label: const Text('إرسال الطلب إلى المخزن'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (!store.dayOpen) {
          return Scaffold(
            appBar: AppBar(title: const Text('طلب بضاعة من المخزن')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('ابدأ اليوم أولاً ثم اطلب البضاعة.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kMuted)),
              ),
            ),
          );
        }
        final order = store.loadOrder;
        if (order == null) return _newRequest();
        final ready = order.isReady;
        return Scaffold(
          appBar: AppBar(title: const Text('طلب بضاعة من المخزن')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            children: [
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('طلب تحميل ${order.no}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        Pill(ready ? 'جاهز للاستلام' : 'بانتظار التجهيز',
                            bg: ready ? kCreamBg : kWarnBg,
                            fg: ready ? kPrimaryDark : kWarn),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final e in order.requested.entries)
                      KV(
                          store.product(e.key).name,
                          ready
                              ? 'طُلب ${e.value} · جُهّز ${order.approved[e.key] ?? 0}'
                              : '${e.value} ${store.product(e.key).uom}',
                          valueColor: ready &&
                                  (order.approved[e.key] ?? 0) != e.value
                              ? kWarn
                              : null),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Notice(
                  ready
                      ? 'جهّز أمين المخزن الحمولة. عُدَّها معه وأكّد الاستلام لتدخل مخزون السيارة.'
                      : 'الطلب عند أمين المخزن. في هذه النسخة التجريبية: ادخل بحساب أمين المخزن وجهّز الطلب، ثم عُد إلى هذا الحساب للاستلام.',
                  warn: !ready),
            ],
          ),
          bottomNavigationBar: BottomBar(
            children: [
              if (ready)
                FilledButton.icon(
                  onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => const LoadScreen())),
                  icon: const Icon(Icons.inventory_2_outlined),
                  label: const Text('استلام الحمولة'),
                )
              else
                OutlinedButton(
                  onPressed: _cancel,
                  child: const Text('إلغاء الطلب'),
                ),
            ],
          ),
        );
      },
    );
  }
}
