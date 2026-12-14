import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'customer.dart';

/// Short label and colours for a customer's visit state today.
class VisitLook {
  final String text;
  final Color bg;
  final Color fg;
  const VisitLook(this.text, this.bg, this.fg);
}

VisitLook visitLook(Customer c) {
  final v = store.visits[c.id];
  if (v == null) {
    if (c.balance > 0) return const VisitLook('عليه دين', kWarnBg, kWarn);
    return const VisitLook('لم يُزر', kBg, kMuted);
  }
  if (v == 'sale') return const VisitLook('تم البيع', kCreamBg, kPrimaryDark);
  if (v == 'order') return const VisitLook('تم الطلب', kCreamBg, kPrimaryDark);
  if (v == 'collect') return const VisitLook('تم التحصيل', kCreamBg, kPrimaryDark);
  if (v == 'return') return const VisitLook('مرتجع', kTrack, kInk);
  return const VisitLook('بلا بيع', kTrack, kInk);
}

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final all = store.customers;
        final list = _query.isEmpty
            ? all
            : all
                .where((c) =>
                    c.name.contains(_query) || c.area.contains(_query))
                .toList();
        final done = store.visitsDone;
        final progress = all.isEmpty ? 0.0 : done / all.length;
        return Scaffold(
          appBar: AppBar(title: const Text('خط سير اليوم')),
          body: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('خط الكرادة والجادرية',
                            style: TextStyle(fontSize: 13, color: kMuted)),
                        Text('$done من ${all.length} زيارة',
                            style:
                                const TextStyle(fontSize: 13, color: kMuted)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: kTrack,
                        color: kPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'بحث بالاسم أو المنطقة',
                        prefixIcon: Icon(Icons.search),
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _query = v.trim()),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final c = list[i];
                    final look = visitLook(c);
                    final number = all.indexOf(c) + 1;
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
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                                builder: (_) =>
                                    CustomerScreen(customerId: c.id)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: kTrack,
                                  child: Text('$number',
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: kInk)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(c.name,
                                          style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 2),
                                      Text(
                                          '${c.area} · الرصيد ${iqd(c.balance)}',
                                          style: const TextStyle(
                                              fontSize: 12, color: kMuted)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Pill(look.text, bg: look.bg, fg: look.fg),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
