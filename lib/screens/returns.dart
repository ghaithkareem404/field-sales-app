import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';

/// Customer return: good stock goes back on the van, damaged stock is kept apart.
class ReturnScreen extends StatefulWidget {
  final String customerId;
  const ReturnScreen({super.key, required this.customerId});

  @override
  State<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends State<ReturnScreen> {
  final Map<String, int> _qty = {};
  bool _damaged = false;

  int get _total {
    var t = 0;
    for (final p in store.products) {
      t += (_qty[p.id] ?? 0) * p.price;
    }
    return t;
  }

  void _save() {
    final c = store.customer(widget.customerId);
    if (_total <= 0) {
      toast(context, 'حدد الكمية المرتجعة.');
      return;
    }
    final doc = store.saveReturn(c, _qty, _damaged);
    toast(context, 'سُجّل المرتجع ${doc.no} بقيمة ${iqd(doc.total)}.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = store.customer(widget.customerId);
    return Scaffold(
      appBar: AppBar(title: Text('مرتجع · ${c.name}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        children: [
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('البضاعة تالفة'),
              subtitle: Text(_damaged
                  ? 'تُفصل في خانة التالف ولا تعود للبيع'
                  : 'سليمة وتعود إلى مخزون السيارة'),
              value: _damaged,
              onChanged: (v) => setState(() => _damaged = v),
            ),
          ),
          const SizedBox(height: 12),
          for (final p in store.products)
            ProductQtyRow(
              name: p.name,
              detail: iqd(p.price),
              value: _qty[p.id] ?? 0,
              max: 999,
              onChanged: (v) => setState(() => _qty[p.id] = v),
            ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          KV('قيمة المرتجع', iqd(_total), strong: true),
          KV('رصيد الزبون بعد المرتجع', iqd(c.balance - _total)),
          const SizedBox(height: 8),
          FilledButton(onPressed: _save, child: const Text('حفظ المرتجع')),
        ],
      ),
    );
  }
}
