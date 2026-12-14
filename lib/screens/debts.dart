import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';
import 'collect.dart';

/// Debt collection: every customer on the route who owes money, largest
/// first, with what this rep has collected today.
class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final list = store.debtors;
        final mine = store.myPayments;
        return Scaffold(
          appBar: AppBar(title: const Text('استحصال الديون')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            children: [
              Panel(
                child: Column(
                  children: [
                    KV('إجمالي الديون على الخط', iqd(store.totalDebt),
                        strong: true,
                        valueColor: store.totalDebt > 0 ? kWarn : kInk),
                    KV('زبائن عليهم ديون', '${list.length}'),
                    const Divider(height: 18),
                    KV('حصّلتَ اليوم', iqd(store.collectedToday),
                        valueColor: kPrimaryDark),
                    KV('سندات القبض', '${mine.length}'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (!store.dayOpen) ...[
                const Notice('ابدأ اليوم أولاً لتتمكن من استلام النقد.'),
                const SizedBox(height: 12),
              ],
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('لا توجد ديون مستحقة على زبائن الخط.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kMuted)),
                ),
              for (final c in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: kBorder),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        if (!store.dayOpen) {
                          toast(context, 'ابدأ اليوم أولاً.');
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) =>
                                  CollectScreen(customerId: c.id)),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.name,
                                      style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text(
                                      c.creditLimit == 0
                                          ? '${c.area} · زبون نقدي'
                                          : '${c.area} · الحد ${iqd(c.creditLimit)}',
                                      style: const TextStyle(
                                          fontSize: 12, color: kMuted)),
                                ],
                              ),
                            ),
                            Text(iqd(c.balance),
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: kWarn)),
                            const SizedBox(width: 6),
                            const Icon(Icons.chevron_left, color: kMuted),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (mine.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text('ما حصّلته اليوم',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final p in mine.reversed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Panel(
                      child: KV(
                          '${store.customer(p.customerId).name} · ${p.no} · ${hm(p.time)}',
                          iqd(p.amount)),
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
