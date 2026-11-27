import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

final AppStore store = AppStore();

/// Holds all demo data and business rules. Everything is local to the phone;
/// "sync" is simulated until the platform server exists.
class AppStore extends ChangeNotifier {
  static const String _key = 'fs_state_v1';

  static const String repName = 'علي حسن';
  static const String repFirstName = 'علي';
  static const String vanCode = 'VAN-03';
  static const String demoPin = '1234';
  static const int maxDiscountPct = 5;
  static const int dailyCreditCap = 500000;

  final List<Product> products = const [
    Product('p1', 'مياه 0.5 لتر · شدة 12', 'شدة', 3000),
    Product('p2', 'مياه 1.5 لتر · شدة 6', 'شدة', 3500),
    Product('p3', 'مياه 0.33 لتر · شدة 20', 'شدة', 4000),
    Product('p4', 'عبوة 19 لتر', 'عبوة', 2500),
    Product('p5', 'أكواب 200 مل · كرتون', 'كرتون', 6000),
    Product('p6', 'مياه 5 لتر · شدة 4', 'شدة', 4500),
  ];

  final List<Promo> promos = const [
    Promo(
      id: 'pr1',
      name: 'اشترِ 10 شدات 0.5 لتر واحصل على شدة مجاناً',
      type: 'free',
      productId: 'p1',
      minQty: 10,
      freeQty: 1,
    ),
    Promo(
      id: 'pr2',
      name: 'خصم 5% على 1.5 لتر عند 10 شدات فأكثر',
      type: 'percent',
      productId: 'p2',
      minQty: 10,
      percent: 5,
    ),
  ];

  List<Customer> customers = [];
  Map<String, int> vanStock = {};
  Map<String, int> damaged = {};
  Map<String, int> whStock = {};
  List<Invoice> invoices = [];
  List<Payment> payments = [];
  List<ReturnDoc> returns = [];
  List<PreOrder> orders = [];
  Map<String, String> visits = {};
  LoadOrder? loadOrder;

  bool loggedIn = false;
  bool dayOpen = false;
  bool offline = false;
  int mode = 0; // 0 = cash van, 1 = pre-sales
  int cashInHand = 0;
  int invSeq = 124;
  int paySeq = 31;
  int retSeq = 8;
  int ordSeq = 57;
  int loadSeq = 142;
  DateTime? lastSync;
  String? lastSettlement;

  // ---------- lookups ----------

  Product product(String id) => products.firstWhere((p) => p.id == id);

  Customer customer(String id) => customers.firstWhere((c) => c.id == id);

  List<Promo> promosFor(String productId) =>
      promos.where((p) => p.productId == productId).toList();

  int stockOf(String productId) => vanStock[productId] ?? 0;

  int get salesToday => invoices.fold<int>(0, (a, i) => a + i.total);

  int get creditToday => invoices.fold<int>(0, (a, i) => a + i.unpaid);

  int get collectedToday => payments.fold<int>(0, (a, p) => a + p.amount);

  int get visitsDone => visits.length;

  int get pendingCount =>
      invoices.where((e) => !e.synced).length +
      payments.where((e) => !e.synced).length +
      returns.where((e) => !e.synced).length +
      orders.where((e) => !e.synced).length;

  // ---------- seed and persistence ----------

  Map<String, int> _defaultLoad() =>
      {'p1': 50, 'p2': 34, 'p3': 25, 'p4': 25, 'p5': 15, 'p6': 12};

  void _seed() {
    customers = [
      Customer('c1', 'أسواق النور', 'الكرادة داخل', 0, 300000),
      Customer('c2', 'ماركت الريان', 'الكرادة داخل', 125000, 250000),
      Customer('c3', 'مطعم دجلة', 'شارع العطار', 0, 500000),
      Customer('c4', 'سوبرماركت الزهراء', 'شارع العطار', 340000, 500000),
      Customer('c5', 'كافتيريا الجامعة', 'الجادرية', 0, 200000),
      Customer('c6', 'أسواق البركة', 'الجادرية', 60000, 300000),
      Customer('c7', 'مخبز السنابل', 'الجادرية', 0, 150000),
      Customer('c8', 'صيدلية الشفاء', 'العرصات', 0, 0),
    ];
    vanStock = {'p1': 10, 'p2': 6, 'p3': 0, 'p4': 5, 'p5': 0, 'p6': 0};
    damaged = {};
    whStock = {'p1': 420, 'p2': 260, 'p3': 90, 'p4': 180, 'p5': 75, 'p6': 140};
    invoices = [];
    payments = [];
    returns = [];
    orders = [];
    visits = {};
    loadSeq = 142;
    loadOrder = LoadOrder('LD-0142', _defaultLoad());
    loggedIn = false;
    dayOpen = false;
    offline = false;
    mode = 0;
    cashInHand = 0;
    invSeq = 124;
    paySeq = 31;
    retSeq = 8;
    ordSeq = 57;
    lastSync = null;
    lastSettlement = null;
  }

  Map<String, int> _intMap(dynamic m) =>
      (m as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int));

  Map<String, dynamic> _toJson() => {
        'bal': {for (final c in customers) c.id: c.balance},
        'van': vanStock,
        'dmg': damaged,
        'wh': whStock,
        'inv': invoices.map((e) => e.toJson()).toList(),
        'pay': payments.map((e) => e.toJson()).toList(),
        'ret': returns.map((e) => e.toJson()).toList(),
        'ord': orders.map((e) => e.toJson()).toList(),
        'vis': visits,
        'load': loadOrder?.toJson(),
        'in': loggedIn,
        'day': dayOpen,
        'off': offline,
        'mode': mode,
        'cash': cashInHand,
        'invSeq': invSeq,
        'paySeq': paySeq,
        'retSeq': retSeq,
        'ordSeq': ordSeq,
        'loadSeq': loadSeq,
        'sync': lastSync?.toIso8601String(),
        'settle': lastSettlement,
      };

  void _fromJson(Map<String, dynamic> j) {
    final bal = _intMap(j['bal']);
    for (final c in customers) {
      c.balance = bal[c.id] ?? c.balance;
    }
    vanStock = _intMap(j['van']);
    damaged = _intMap(j['dmg']);
    whStock = _intMap(j['wh']);
    invoices = (j['inv'] as List)
        .map((e) => Invoice.fromJson(e as Map<String, dynamic>))
        .toList();
    payments = (j['pay'] as List)
        .map((e) => Payment.fromJson(e as Map<String, dynamic>))
        .toList();
    returns = (j['ret'] as List)
        .map((e) => ReturnDoc.fromJson(e as Map<String, dynamic>))
        .toList();
    orders = (j['ord'] as List)
        .map((e) => PreOrder.fromJson(e as Map<String, dynamic>))
        .toList();
    visits = (j['vis'] as Map<String, dynamic>)
        .map((k, v) => MapEntry(k, v as String));
    final load = j['load'];
    loadOrder =
        load == null ? null : LoadOrder.fromJson(load as Map<String, dynamic>);
    loggedIn = j['in'] as bool;
    dayOpen = j['day'] as bool;
    offline = j['off'] as bool;
    mode = j['mode'] as int;
    cashInHand = j['cash'] as int;
    invSeq = j['invSeq'] as int;
    paySeq = j['paySeq'] as int;
    retSeq = j['retSeq'] as int;
    ordSeq = j['ordSeq'] as int;
    loadSeq = j['loadSeq'] as int;
    final sync = j['sync'];
    lastSync = sync == null ? null : DateTime.parse(sync as String);
    lastSettlement = j['settle'] as String?;
  }

  Future<void> load() async {
    _seed();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        _fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {
      _seed();
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(_toJson()));
    } catch (_) {
      // Demo build: a failed save only loses state on restart.
    }
  }

  void _commit() {
    notifyListeners();
    _save();
  }

  void resetDemo() {
    _seed();
    loggedIn = true;
    _commit();
  }

  // ---------- session ----------

  bool login(String pin) {
    if (pin != demoPin) return false;
    loggedIn = true;
    _commit();
    return true;
  }

  void logout() {
    loggedIn = false;
    _commit();
  }

  void setMode(int m) {
    mode = m;
    _commit();
  }

  void setOffline(bool v) {
    offline = v;
    _commit();
  }

  void startDay() {
    dayOpen = true;
    _commit();
  }

  // ---------- loading ----------

  void confirmLoad(Map<String, int> received) {
    final order = loadOrder;
    if (order == null) return;
    received.forEach((id, qty) {
      vanStock[id] = (vanStock[id] ?? 0) + qty;
      whStock[id] = (whStock[id] ?? 0) - qty;
    });
    loadOrder = null;
    _commit();
  }

  // ---------- pricing ----------

  Calc calc(Map<String, int> qty, {required bool fromVan, int discountPct = 0}) {
    final lines = <DocLine>[];
    final notes = <String>[];
    var subtotal = 0;
    var promoDiscount = 0;
    for (final p in products) {
      final q = qty[p.id] ?? 0;
      if (q <= 0) continue;
      var disc = 0;
      for (final pr in promos) {
        if (pr.productId != p.id || pr.type != 'percent' || q < pr.minQty) {
          continue;
        }
        disc += (q * p.price * pr.percent / 100).round();
        notes.add(pr.name);
      }
      lines.add(
          DocLine(productId: p.id, qty: q, price: p.price, discount: disc));
      subtotal += q * p.price;
      promoDiscount += disc;
      for (final pr in promos) {
        if (pr.productId != p.id || pr.type != 'free' || q < pr.minQty) {
          continue;
        }
        var free = (q ~/ pr.minQty) * pr.freeQty;
        if (fromVan) {
          final left = stockOf(p.id) - q;
          if (free > left) free = left;
        }
        if (free > 0) {
          lines.add(DocLine(
              productId: p.id, qty: free, price: p.price, free: true));
          notes.add(pr.name);
        }
      }
    }
    final afterPromo = subtotal - promoDiscount;
    final manual = (afterPromo * discountPct / 100).round();
    return Calc(
        lines, subtotal, promoDiscount, manual, afterPromo - manual, notes);
  }

  /// Returns a reason when the unpaid part of a sale is not allowed, else null.
  String? creditBlock(Customer c, int unpaid) {
    if (unpaid <= 0) return null;
    if (c.creditLimit == 0) return 'هذا الزبون نقدي فقط، لا يُباع له بالآجل.';
    final available = c.creditLimit - c.balance;
    if (unpaid > available) {
      final shown = available < 0 ? 0 : available;
      return 'يتجاوز حد ائتمان الزبون. المتاح له $shown دينار.';
    }
    if (creditToday + unpaid > dailyCreditCap) {
      return 'يتجاوز سقف البيع الآجل اليومي المحدد لك.';
    }
    return null;
  }

  // ---------- documents ----------

  Invoice saveInvoice(Customer c, Calc k, int paid) {
    final inv = Invoice(
      no: 'VAN03-${invSeq.toString().padLeft(6, '0')}',
      customerId: c.id,
      time: DateTime.now(),
      lines: k.lines,
      subtotal: k.subtotal,
      discount: k.promoDiscount + k.manualDiscount,
      total: k.total,
      paid: paid,
    );
    invSeq++;
    for (final l in k.lines) {
      vanStock[l.productId] = stockOf(l.productId) - l.qty;
    }
    c.balance += k.total - paid;
    cashInHand += paid;
    invoices.add(inv);
    visits[c.id] = 'sale';
    _commit();
    return inv;
  }

  PreOrder saveOrder(Customer c, Calc k, String delivery) {
    final overLimit = c.creditLimit > 0 && c.balance + k.total > c.creditLimit;
    final order = PreOrder(
      no: 'SO-${ordSeq.toString().padLeft(5, '0')}',
      customerId: c.id,
      lines: k.lines,
      total: k.total,
      status: overLimit ? 'pending' : 'approved',
      delivery: delivery,
      time: DateTime.now(),
    );
    ordSeq++;
    orders.add(order);
    if (visits[c.id] != 'sale') visits[c.id] = 'order';
    _commit();
    return order;
  }

  Payment collect(Customer c, int amount) {
    final pay = Payment(
      no: 'RC-${paySeq.toString().padLeft(5, '0')}',
      customerId: c.id,
      amount: amount,
      time: DateTime.now(),
    );
    paySeq++;
    c.balance -= amount;
    cashInHand += amount;
    payments.add(pay);
    visits.putIfAbsent(c.id, () => 'collect');
    _commit();
    return pay;
  }

  ReturnDoc saveReturn(Customer c, Map<String, int> qty, bool isDamaged) {
    final lines = <DocLine>[];
    var total = 0;
    for (final p in products) {
      final q = qty[p.id] ?? 0;
      if (q <= 0) continue;
      lines.add(DocLine(productId: p.id, qty: q, price: p.price));
      total += q * p.price;
      if (isDamaged) {
        damaged[p.id] = (damaged[p.id] ?? 0) + q;
      } else {
        vanStock[p.id] = stockOf(p.id) + q;
      }
    }
    final doc = ReturnDoc(
      no: 'RT-${retSeq.toString().padLeft(5, '0')}',
      customerId: c.id,
      lines: lines,
      total: total,
      damaged: isDamaged,
      time: DateTime.now(),
    );
    retSeq++;
    c.balance -= total;
    returns.add(doc);
    visits.putIfAbsent(c.id, () => 'return');
    _commit();
    return doc;
  }

  void noSale(Customer c, String reason) {
    visits[c.id] = 'none:$reason';
    _commit();
  }

  // ---------- sync and day end ----------

  Future<bool> sync() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (offline) return false;
    for (final e in invoices) {
      e.synced = true;
    }
    for (final e in payments) {
      e.synced = true;
    }
    for (final e in returns) {
      e.synced = true;
    }
    for (final e in orders) {
      e.synced = true;
    }
    lastSync = DateTime.now();
    _commit();
    return true;
  }

  Settlement closeDay(int deliveredCash, Map<String, int> counted) {
    final diff = <String, int>{};
    for (final p in products) {
      final expected = stockOf(p.id);
      final c = counted[p.id] ?? expected;
      if (c != expected) diff[p.id] = c - expected;
      vanStock[p.id] = c;
    }
    final result = Settlement(cashInHand, deliveredCash, diff);
    final parts = <String>[
      'النقد المتوقع $cashInHand، المسلّم $deliveredCash',
      diff.isEmpty ? 'الجرد مطابق' : 'فروقات جرد في ${diff.length} صنف',
    ];
    lastSettlement = parts.join(' · ');
    cashInHand = 0;
    invoices = [];
    payments = [];
    returns = [];
    visits = {};
    dayOpen = false;
    loadSeq++;
    loadOrder = LoadOrder('LD-${loadSeq.toString().padLeft(4, '0')}', _defaultLoad());
    _commit();
    return result;
  }
}
