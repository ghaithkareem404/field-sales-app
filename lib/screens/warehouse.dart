import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'sync.dart';

String orderStatusLabel(String status) {
  if (status == 'pending') return 'بانتظار الاعتماد';
  if (status == 'approved') return 'بانتظار التجهيز';
  if (status == 'prepared') return 'جاهز للتسليم';
  if (status == 'delivered') return 'تم التسليم';
  return status;
}

/// Home of the warehouse account: prepares van loads and pre-sales orders,
/// then delivers the orders.
class WarehouseHome extends StatelessWidget {
  const WarehouseHome({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _handOver(BuildContext context) async {
    final amount = store.cashInHand;
    if (amount <= 0) {
      toast(context, 'لا يوجد نقد بالعهدة.');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسليم النقد لأمين الصندوق'),
        content: Text('المبلغ المستلم عند التسليم: ${iqd(amount)}'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('تأكيد التسليم')),
        ],
      ),
    );
    if (ok == true) {
      store.handOverCash();
      if (context.mounted) toast(context, 'سُلّم النقد.');
    }
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      );

  Widget _orderCard(BuildContext context, PreOrder o) {
    final c = store.customer(o.customerId);
    final waiting = o.status == 'approved' || o.status == 'pending';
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
          onTap: () => _open(context, OrderWorkScreen(orderNo: o.no)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(c.name,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                    Pill(orderStatusLabel(o.status),
                        bg: waiting ? kWarnBg : kCreamBg,
                        fg: waiting ? kWarn : kPrimaryDark),
                  ],
                ),
                const SizedBox(height: 6),
                KV('${o.no} · التسليم ${o.delivery}', iqd(o.total)),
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
        final load = store.loadOrder;
        final open =
            store.orders.where((o) => o.status != 'delivered').toList();
        final done = store.orders
            .where((o) => o.status == 'delivered')
            .toList()
            .reversed
            .toList();
        return Scaffold(
          appBar: AppBar(
            title: Text('أهلاً، ${store.user.firstName}'),
            actions: [
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'sync') _open(context, const SyncScreen());
                  if (v == 'logout') store.logout();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem<String>(
                      value: 'logout', child: Text('تبديل الحساب')),
                  PopupMenuItem<String>(
                      value: 'sync', child: Text('المزامنة')),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Text('${dayLabel(DateTime.now())} · ${store.user.roleLabel}',
                  style: const TextStyle(fontSize: 13, color: kMuted)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Panel(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('بانتظار التجهيز',
                              style: TextStyle(fontSize: 12, color: kMuted)),
                          const SizedBox(height: 4),
                          Text(
                              '${store.ordersWith('approved') + (load != null && !load.isReady ? 1 : 0)}',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Panel(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('جاهز للتسليم',
                              style: TextStyle(fontSize: 12, color: kMuted)),
                          const SizedBox(height: 4),
                          Text('${store.ordersWith('prepared')}',
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Panel(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('نقد بالعهدة',
                              style: TextStyle(fontSize: 12, color: kMuted)),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(money(store.cashInHand),
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _title('طلبات تحميل السيارات'),
              if (load == null)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Panel(
                    child: Text('لا توجد طلبات تحميل.',
                        style: TextStyle(fontSize: 14, color: kMuted)),
                  ),
                )
              else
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
                      onTap: load.isReady
                          ? null
                          : () => _open(context, const PrepareLoadScreen()),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${load.no} · سيارة VAN-03',
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600)),
                                Pill(
                                    load.isReady
                                        ? 'بانتظار استلام المندوب'
                                        : 'بانتظار التجهيز',
                                    bg: load.isReady ? kCreamBg : kWarnBg,
                                    fg: load.isReady ? kPrimaryDark : kWarn),
                              ],
                            ),
                            const SizedBox(height: 6),
                            KV('الأصناف المطلوبة',
                                '${load.requested.length} · طُلب ${hm(load.time)}'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              _title('الطلبات المسبقة'),
              if (open.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Panel(
                    child: Text('لا توجد طلبات مفتوحة.',
                        style: TextStyle(fontSize: 14, color: kMuted)),
                  ),
                ),
              for (final o in open) _orderCard(context, o),
              if (done.isNotEmpty) ...[
                const SizedBox(height: 6),
                _title('سُلّمت'),
                for (final o in done) _orderCard(context, o),
              ],
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _open(context, const WarehouseStockScreen()),
                icon: const Icon(Icons.warehouse_outlined),
                label: const Text('رصيد المخزن'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _handOver(context),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('تسليم النقد لأمين الصندوق'),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The warehouse keeper prepares a van load: what he can give of each line.
class PrepareLoadScreen extends StatefulWidget {
  const PrepareLoadScreen({super.key});

  @override
  State<PrepareLoadScreen> createState() => _PrepareLoadScreenState();
}

class _PrepareLoadScreenState extends State<PrepareLoadScreen> {
  final Map<String, int> _prepared = {};

  @override
  void initState() {
    super.initState();
    final order = store.loadOrder;
    if (order == null) return;
    order.requested.forEach((id, q) {
      final available = store.whStock[id] ?? 0;
      _prepared[id] = q > available ? available : q;
    });
  }

  void _ready() {
    final error = store.prepareLoad(_prepared);
    if (error != null) {
      toast(context, error);
      return;
    }
    toast(context, 'الحمولة جاهزة. بانتظار استلام المندوب.');
    Navigator.pop(context);
  }

  Future<void> _reject() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('رفض طلب التحميل؟'),
        content: const Text('يُلغى الطلب ويستطيع المندوب إرسال طلب جديد.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('رجوع')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('رفض الطلب')),
        ],
      ),
    );
    if (ok == true) {
      store.rejectLoad();
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = store.loadOrder;
    if (order == null || order.isReady) {
      return Scaffold(
        appBar: AppBar(title: const Text('تجهيز حمولة')),
        body: const Center(
          child: Text('لا يوجد طلب بانتظار التجهيز.',
              style: TextStyle(color: kMuted)),
        ),
      );
    }
    var short = 0;
    for (final e in order.requested.entries) {
      if ((_prepared[e.key] ?? 0) < e.value) short++;
    }
    return Scaffold(
      appBar: AppBar(title: Text('تجهيز ${order.no}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        children: [
          const Notice(
              'جهّز الكمية المتوفرة من كل صنف. الرصيد يخرج من المخزن عند تأكيد المندوب للاستلام.',
              warn: false),
          const SizedBox(height: 12),
          for (final e in order.requested.entries)
            ProductQtyRow(
              name: store.product(e.key).name,
              detail:
                  'المطلوب ${e.value} · بالمخزن ${store.whStock[e.key] ?? 0}',
              note: (_prepared[e.key] ?? 0) == e.value
                  ? null
                  : 'نقص: ${e.value - (_prepared[e.key] ?? 0)}',
              value: _prepared[e.key] ?? 0,
              max: e.value < (store.whStock[e.key] ?? 0)
                  ? e.value
                  : (store.whStock[e.key] ?? 0),
              onChanged: (v) => setState(() => _prepared[e.key] = v),
            ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          KV('${order.requested.length} أصناف',
              short == 0 ? 'كلها متوفرة' : '$short فيها نقص',
              valueColor: short == 0 ? kPrimaryDark : kWarn),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _ready,
            child: const Text('الحمولة جاهزة للاستلام'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: _reject, child: const Text('رفض الطلب')),
        ],
      ),
    );
  }
}

/// One pre-sales order through its steps: approve, prepare, deliver.
class OrderWorkScreen extends StatefulWidget {
  final String orderNo;
  const OrderWorkScreen({super.key, required this.orderNo});

  @override
  State<OrderWorkScreen> createState() => _OrderWorkScreenState();
}

class _OrderWorkScreenState extends State<OrderWorkScreen> {
  final TextEditingController _paid = TextEditingController();

  @override
  void dispose() {
    _paid.dispose();
    super.dispose();
  }

  void _prepare(PreOrder o) {
    final error = store.prepareOrder(o);
    toast(context, error ?? 'جُهّز الطلب وخرجت بضاعته من رصيد المخزن.');
  }

  void _deliver(PreOrder o) {
    final error = store.deliverOrder(o, parseInt(_paid.text));
    if (error != null) {
      toast(context, error);
      return;
    }
    toast(context, 'سُلّم الطلب للزبون.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final matches =
            store.orders.where((o) => o.no == widget.orderNo).toList();
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('طلب مسبق')),
            body: const Center(child: Text('الطلب غير موجود.')),
          );
        }
        final o = matches.first;
        final c = store.customer(o.customerId);
        final cashOnly = c.creditLimit == 0;
        final paid = parseInt(_paid.text);
        final credit = o.total - paid;
        return Scaffold(
          appBar: AppBar(title: Text('طلب ${o.no}')),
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
                        Flexible(
                          child: Text(c.name,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                        ),
                        Pill(orderStatusLabel(o.status)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    KV('المنطقة', c.area),
                    KV('موعد التسليم', o.delivery),
                    KV('رصيد الزبون الحالي', iqd(c.balance)),
                    KV('حد الائتمان',
                        cashOnly ? 'نقدي فقط' : iqd(c.creditLimit)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('الأصناف',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    for (final l in o.lines)
                      KV(
                          l.free
                              ? '${store.product(l.productId).name} (مجاني)'
                              : store.product(l.productId).name,
                          '${l.qty} · بالمخزن ${store.whStock[l.productId] ?? 0}'),
                    const Divider(height: 18),
                    KV('إجمالي الطلب', iqd(o.total), strong: true),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (o.status == 'pending')
                const Notice(
                    'الطلب يتجاوز حد ائتمان الزبون وينتظر اعتماد أدمن المبيعات. في هذه النسخة التجريبية يمكنك اعتماده من هنا.'),
              if (o.status == 'prepared') ...[
                TextField(
                  controller: _paid,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700),
                  decoration: const InputDecoration(
                    labelText: 'المبلغ المستلم عند التسليم',
                    suffixText: 'د.ع',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () =>
                      setState(() => _paid.text = o.total.toString()),
                  child: const Text('كامل المبلغ'),
                ),
                const SizedBox(height: 10),
                Notice(
                    cashOnly
                        ? 'زبون نقدي: يُستلم المبلغ كاملاً عند التسليم.'
                        : credit > 0
                            ? 'يُقيَّد ${iqd(credit)} ديناً على الزبون ويُستحصل لاحقاً.'
                            : 'الطلب مدفوع كاملاً.',
                    warn: cashOnly || credit > 0),
              ],
              if (o.status == 'delivered')
                Notice(
                    'سُلّم الطلب. المستلم نقداً ${iqd(o.paidOnDelivery)}، والباقي ${iqd(o.total - o.paidOnDelivery)} قُيّد على الزبون.',
                    warn: false),
            ],
          ),
          bottomNavigationBar: o.status == 'delivered'
              ? null
              : BottomBar(
                  children: [
                    if (o.status == 'pending')
                      FilledButton(
                        onPressed: () => store.approveOrder(o),
                        child: const Text('اعتماد الطلب (محاكاة الأدمن)'),
                      ),
                    if (o.status == 'approved')
                      FilledButton.icon(
                        onPressed: () => _prepare(o),
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: const Text('تم تجهيز الطلب'),
                      ),
                    if (o.status == 'prepared')
                      FilledButton.icon(
                        onPressed: () => _deliver(o),
                        icon: const Icon(Icons.local_shipping_outlined),
                        label: const Text('تأكيد التسليم للزبون'),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class WarehouseStockScreen extends StatelessWidget {
  const WarehouseStockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('رصيد المخزن')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            children: [
              for (final p in store.products)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Panel(
                    child: KV(p.name, '${store.whStock[p.id] ?? 0} ${p.uom}'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
