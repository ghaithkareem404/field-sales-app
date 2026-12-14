import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../ui.dart';
import 'customers.dart';
import 'debts.dart';
import 'documents.dart';
import 'end_day.dart';
import 'load.dart';
import 'load_request.dart';
import 'orders.dart';
import 'start_day.dart';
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
    final iconColor = primary ? kCream : (warn ? kWarn : kPrimary);
    return Material(
      color: primary ? kPrimary : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: primary ? kPrimary : kBorder),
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

  /// Money and stock only move inside an open day.
  void _needsDay(BuildContext context, Widget screen) {
    if (!store.dayOpen) {
      toast(context, 'ابدأ اليوم أولاً.');
      return;
    }
    _open(context, screen);
  }

  Widget _banner(BuildContext context,
      {required IconData icon,
      required String text,
      required VoidCallback onTap,
      bool warn = true}) {
    final fg = warn ? kWarn : kPrimaryDark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: warn ? kWarnBg : kCreamBg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icon, color: fg),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(text,
                      style: TextStyle(
                          color: fg,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ),
                Icon(Icons.chevron_left, color: fg),
              ],
            ),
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
        final van = store.isVan;
        final debtors = store.debtors.length;
        return Scaffold(
          appBar: AppBar(
            title: Text('أهلاً، ${store.user.firstName}'),
            actions: [
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'reset') _confirmReset(context);
                  if (v == 'logout') store.logout();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem<String>(
                      value: 'logout', child: Text('تبديل الحساب')),
                  PopupMenuItem<String>(
                      value: 'reset',
                      child: Text('إعادة ضبط البيانات التجريبية')),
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
                        van
                            ? '${dayLabel(DateTime.now())} · سيارة ${store.vanCode}'
                            : '${dayLabel(DateTime.now())} · ${store.user.roleLabel}',
                        style: const TextStyle(fontSize: 13, color: kMuted)),
                  ),
                  Pill(store.dayOpen ? 'اليوم مفتوح' : 'اليوم لم يبدأ',
                      bg: store.dayOpen ? kCreamBg : kTrack,
                      fg: store.dayOpen ? kPrimaryDark : kInk),
                ],
              ),
              const SizedBox(height: 12),
              Material(
                color: kPrimaryDark,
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
                                color: kCream,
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
                  if (van)
                    _stat('مبيعات اليوم', money(store.salesToday),
                        'د.ع · ${store.invoices.length} فواتير')
                  else
                    _stat('طلبات اليوم', money(store.ordersTodayTotal),
                        'د.ع · ${store.ordersToday.length} طلبات'),
                  const SizedBox(width: 10),
                  _stat('النقد بالعهدة', money(store.cashInHand), 'د.ع'),
                  const SizedBox(width: 10),
                  _stat('الزيارات',
                      '${store.visitsDone} / ${store.customers.length}',
                      'منجزة'),
                ],
              ),
              const SizedBox(height: 14),
              if (settlement != null && !store.dayOpen) ...[
                Notice('آخر تسوية: $settlement', warn: false),
                const SizedBox(height: 12),
              ],
              if (!store.dayOpen) ...[
                FilledButton.icon(
                  onPressed: () => _open(context, const StartDayScreen()),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('بداية اليوم'),
                ),
                const SizedBox(height: 12),
              ],
              if (van && store.dayOpen && load == null)
                _banner(context,
                    icon: Icons.add_shopping_cart,
                    text: 'اطلب بضاعة من المخزن لتحميل السيارة',
                    warn: false,
                    onTap: () => _open(context, const LoadRequestScreen())),
              if (van && load != null && !load.isReady)
                _banner(context,
                    icon: Icons.hourglass_top,
                    text: 'طلب التحميل ${load.no} بانتظار تجهيز المخزن',
                    onTap: () => _open(context, const LoadRequestScreen())),
              if (van && load != null && load.isReady)
                _banner(context,
                    icon: Icons.inventory_2_outlined,
                    text: 'الحمولة ${load.no} جاهزة وبانتظار استلامك',
                    onTap: () => _needsDay(context, const LoadScreen())),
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
                  _action(context,
                      icon: Icons.payments_outlined,
                      label: debtors == 0
                          ? 'استحصال الديون'
                          : 'استحصال الديون ($debtors)',
                      onTap: () => _open(context, const DebtsScreen())),
                  if (van)
                    _action(context,
                        icon: Icons.add_shopping_cart,
                        label: 'طلب بضاعة من المخزن',
                        onTap: () =>
                            _open(context, const LoadRequestScreen())),
                  if (van)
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
                  _action(context,
                      icon: Icons.check_circle_outline,
                      label: 'إنهاء اليوم',
                      warn: true,
                      onTap: () => _needsDay(context, const EndDayScreen())),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
