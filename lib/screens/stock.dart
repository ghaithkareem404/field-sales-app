import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        var value = 0;
        for (final p in store.products) {
          value += store.stockOf(p.id) * p.price;
        }
        return Scaffold(
          appBar: AppBar(title: const Text('مخزون السيارة')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            children: [
              Panel(
                child: KV('قيمة البضاعة في ${AppStore.vanCode}', iqd(value),
                    strong: true),
              ),
              const SizedBox(height: 12),
              for (final p in store.products)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Panel(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(
                                  (store.damaged[p.id] ?? 0) > 0
                                      ? '${iqd(p.price)} · تالف ${store.damaged[p.id]}'
                                      : iqd(p.price),
                                  style: const TextStyle(
                                      fontSize: 12, color: kMuted)),
                            ],
                          ),
                        ),
                        Text('${store.stockOf(p.id)}',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: store.stockOf(p.id) == 0
                                    ? kMuted
                                    : kInk)),
                        const SizedBox(width: 6),
                        Text(p.uom,
                            style:
                                const TextStyle(fontSize: 12, color: kMuted)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
