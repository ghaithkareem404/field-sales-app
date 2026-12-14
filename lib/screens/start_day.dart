import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';

/// Start of day. The rep confirms what he is starting with before any
/// sale, order or collection is allowed.
class StartDayScreen extends StatefulWidget {
  const StartDayScreen({super.key});

  @override
  State<StartDayScreen> createState() => _StartDayScreenState();
}

class _StartDayScreenState extends State<StartDayScreen> {
  final TextEditingController _odo = TextEditingController();
  bool _stockChecked = false;

  @override
  void dispose() {
    _odo.dispose();
    super.dispose();
  }

  void _start() {
    if (store.isVan && !_stockChecked) {
      toast(context, 'طابق مخزون السيارة الافتتاحي أولاً.');
      return;
    }
    store.startDay(odometer: store.isVan ? parseInt(_odo.text) : null);
    toast(context, 'بدأ اليوم. بالتوفيق.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final van = store.isVan;
    final debtors = store.debtors;
    final stocked =
        store.products.where((p) => store.stockOf(p.id) > 0).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('بداية اليوم')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        children: [
          Panel(
            child: Column(
              children: [
                KV('التاريخ', dayLabel(DateTime.now())),
                KV('المندوب', store.repName),
                if (van) KV('السيارة', store.vanCode),
                KV('خط السير', AppStore.routeName),
                KV('زبائن الخط', '${store.customers.length}'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ديون على الخط',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                KV('زبائن عليهم ديون', '${debtors.length}'),
                KV('إجمالي الديون', iqd(store.totalDebt),
                    valueColor: store.totalDebt > 0 ? kWarn : kInk),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (van) ...[
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('مخزون السيارة الافتتاحي',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  const Text('المرحَّل من اليوم السابق. عُدَّه قبل الانطلاق.',
                      style: TextStyle(fontSize: 12, color: kMuted)),
                  const SizedBox(height: 6),
                  if (stocked.isEmpty)
                    const Text('السيارة فارغة.',
                        style: TextStyle(fontSize: 14, color: kMuted))
                  else
                    for (final p in stocked)
                      KV(p.name, '${store.stockOf(p.id)} ${p.uom}'),
                  const Divider(height: 18),
                  KV('قيمة المخزون', iqd(store.vanStockValue), strong: true),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _stockChecked,
                    onChanged: (v) =>
                        setState(() => _stockChecked = v ?? false),
                    title: const Text('عددتُ المخزون وهو مطابق',
                        style: TextStyle(fontSize: 14)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _odo,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'قراءة عدّاد السيارة (اختياري)',
                suffixText: 'كم',
              ),
            ),
            const SizedBox(height: 12),
          ],
          const Panel(
            child: KV('النقد بالعهدة عند البدء', '0 د.ع'),
          ),
          const SizedBox(height: 12),
          Notice(
              van
                  ? 'بعد بدء اليوم اطلب البضاعة من المخزن، واستلم الحمولة بعد تجهيزها، ثم انطلق على خط السير.'
                  : 'بعد بدء اليوم زر الزبائن بحسب خط السير وسجّل طلباتهم. التجهيز والتسليم يتمان من المخزن.',
              warn: false),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          FilledButton.icon(
            onPressed: _start,
            icon: const Icon(Icons.play_arrow),
            label: const Text('بدء اليوم'),
          ),
        ],
      ),
    );
  }
}
