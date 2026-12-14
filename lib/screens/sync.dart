import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';

/// Shows what is waiting on the phone and uploads it.
/// In this demo build the upload is simulated.
class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _busy = false;

  Future<void> _sync() async {
    setState(() => _busy = true);
    final ok = await store.sync();
    if (!mounted) return;
    setState(() => _busy = false);
    toast(
        context,
        ok
            ? 'اكتملت المزامنة.'
            : 'لا يوجد اتصال. العمليات محفوظة على الهاتف وتُرفع لاحقاً.');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final last = store.lastSync;
        final pendingInvoices = store.invoices.where((e) => !e.synced).length;
        final pendingPayments = store.payments.where((e) => !e.synced).length;
        final pendingReturns = store.returns.where((e) => !e.synced).length;
        final pendingOrders = store.orders.where((e) => !e.synced).length;
        return Scaffold(
          appBar: AppBar(title: const Text('المزامنة')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Panel(
                child: Column(
                  children: [
                    KV('آخر مزامنة ناجحة',
                        last == null ? 'لم تتم بعد' : hm(last)),
                    KV('بانتظار الرفع', '${store.pendingCount} عملية',
                        strong: true,
                        valueColor:
                            store.pendingCount > 0 ? kWarn : kPrimaryDark),
                    const Divider(height: 20),
                    KV('فواتير', '$pendingInvoices'),
                    KV('سندات قبض', '$pendingPayments'),
                    KV('مرتجعات', '$pendingReturns'),
                    KV('طلبات مسبقة', '$pendingOrders'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Panel(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('محاكاة انقطاع الإنترنت'),
                  subtitle: const Text(
                      'للتجربة فقط: فعّلها ثم بِع وحصّل، ولاحظ أن العمل يستمر والمزامنة تنتظر'),
                  value: store.offline,
                  onChanged: store.setOffline,
                ),
              ),
              const SizedBox(height: 12),
              const Notice(
                  'نسخة تجريبية: المزامنة هنا محاكاة، ولا تُرسل البيانات إلى أي خادم بعد.',
                  warn: false),
            ],
          ),
          bottomNavigationBar: BottomBar(
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : _sync,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.sync),
                label: Text(_busy ? 'جارٍ الرفع' : 'مزامنة الآن'),
              ),
            ],
          ),
        );
      },
    );
  }
}
