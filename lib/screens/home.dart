import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';
import 'customers.dart';
import 'documents.dart';
import 'end_day.dart';
import 'load.dart';
import 'orders.dart';
import 'stock.dart';
import 'sync.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إعادة ضبط البيانات التجريبية'),
        content: const Text(
            'تُحذف كل الفواتير والطلبات التي أدخلتها وتعود البيانات إلى حالتها الأولى.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('إعادة الضبط')),
        ],
      ),
    );
    if (ok == true) store.resetDemo();
  }

  Widget _stat(String label, String value, String unit) {
    return Expanded(
      child: Panel(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: kMuted)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 2),
            Text(unit, style: const TextStyle(fontSize: 11, color: kMuted)),
          ],
        ),
      ),
    );
  }

  Widget _action(BuildContext context,
      {required IconData icon,
      required String label,
      required VoidCallback onTap,
      bool primary = false,
      bool warn = false}) {
    final fg = primary ? Colors.white : (warn ? kWarn : kInk);
    final iconColor = primary ? Colors.white : (warn ? kWarn : kGreen);
    return Material(
      color: primary ? kGreen : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: primary ? kGreen : kBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor, size: 26),
              Text(label,
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600, color: fg)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final pending = store.pendingCount;
        final last = store.lastSync;
        final syncText = last == null
            ? 'لم تتم مزامنة بعد · $pending بانتظار الرفع'
            : 'آخر مزامنة ${hm(last)} · $pending بانتظار الرفع';
        final load = store.loadOrder;
        final settlement = store.lastSettlement;
        final cashMode = store.mode == 0;
        return Scaffold(
          appBar: AppBar(
            title: const Text('أهلاً، ${AppStore.repFirstName}'),
            actions: [
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'reset') _confirmReset(context);
                  if (v == 'logout') store.logout();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem<String>(
                      value: 'reset',
                      child: Text('إعادة ضبط البيانات التجريبية')),
                  PopupMenuItem<String>(
                      value: 'logout', child: Text('تسجيل الخروج')),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                        '${dayLabel(DateTime.now())} · سيارة ${AppStore.vanCode}',
                        style: const TextStyle(fontSize: 13, color: kMuted)),
                  ),
                  Pill(store.dayOpen ? 'اليوم مفتوح' : 'اليوم لم يبدأ',
                      bg: store.dayOpen ? kOkBg : kTrack,
                      fg: store.dayOpen ? kGreenDark : kInk),
                ],
              ),
              const SizedBox(height: 12),
              Material(
                color: kGreenDark,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _open(context, const SyncScreen()),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                            store.offline
                                ? Icons.cloud_off_outlined
                                : Icons.sync,
                            color: Colors.white,
                            size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(syncText,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 13)),
                        ),
                        const Text('المزامنة',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _stat('مبيعات اليوم', money(store.salesToday),
                      'د.ع · ${store.invoices.length} فواتير'),
                  const SizedBox(width: 10),
                  _stat('النقد بالعهدة', money(store.cashInHand), 'د.ع'),
                  const SizedBox(width: 10),
                  _stat('الزيارات',
                      '${store.visitsDone} / ${store.customers.length}',
                      'منجزة'),
                ],
              ),
              const SizedBox(height: 14),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment<int>(value: 0, label: Text('بيع مباشر')),
                  ButtonSegment<int>(value: 1, label: Text('طلبات مسبقة')),
                ],
                selected: {store.mode},
                showSelectedIcon: false,
                onSelectionChanged: (s) => store.setMode(s.first),
              ),
              const SizedBox(height: 14),
              if (settlement != null && !store.dayOpen) ...[
                Notice('آخر تسوية: $settlement', warn: false),
                const SizedBox(height: 12),
              ],
              if (!store.dayOpen) ...[
                FilledButton.icon(
                  onPressed: store.startDay,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('بدء اليوم'),
                ),
                const SizedBox(height: 12),
              ],
              if (load != null && cashMode) ...[
                Material(
                  color: kWarnBg,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _open(context, const LoadScreen()),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(Icons.inventory_2_outlined, color: kWarn),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                                'أمر تحميل ${load.no} معتمد وبانتظار استلامك',
                                style: const TextStyle(
                                    color: kWarn,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600)),
                          ),
                          const Icon(Icons.chevron_left, color: kWarn),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.55,
                children: [
                  _action(context,
                      icon: Icons.place_outlined,
                      label: 'الزبائن وخط السير',
                      primary: true,
                      onTap: () => _open(context, const CustomersScreen())),
                  if (cashMode)
                    _action(context,
                        icon: Icons.local_shipping_outlined,
                        label: 'مخزون السيارة',
                        onTap: () => _open(context, const StockScreen()))
                  else
                    _action(context,
                        icon: Icons.assignment_outlined,
                        label: 'طلباتي المسبقة',
                        onTap: () => _open(context, const OrdersScreen())),
                  _action(context,
                      icon: Icons.receipt_long_outlined,
                      label: 'مستندات اليوم',
                      onTap: () => _open(context, const DocumentsScreen())),
                  if (cashMode)
                    _action(context,
                        icon: Icons.assignment_outlined,
                        label: 'طلباتي المسبقة',
                        onTap: () => _open(context, const OrdersScreen()))
                  else
                    _action(context,
                        icon: Icons.local_shipping_outlined,
                        label: 'مخزون السيارة',
                        onTap: () => _open(context, const StockScreen())),
                  _action(context,
                      icon: Icons.sync,
                      label: 'المزامنة',
                      onTap: () => _open(context, const SyncScreen())),
                  _action(context,
                      icon: Icons.check_circle_outline,
                      label: 'إنهاء اليوم',
                      warn: true,
                      onTap: () {
                        if (!store.dayOpen) {
                          toast(context, 'اليوم لم يبدأ بعد.');
                          return;
                        }
                        _open(context, const EndDayScreen());
                      }),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
