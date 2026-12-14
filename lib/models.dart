/// A demo account. role: 'van' (cash van rep), 'presales' (pre-sales rep)
/// or 'warehouse' (prepares loads and orders, delivers).
class DemoUser {
  final String id;
  final String name;
  final String firstName;
  final String role;
  final String roleLabel;
  final String van;
  const DemoUser(this.id, this.name, this.firstName, this.role, this.roleLabel,
      [this.van = '']);
}

class Product {
  final String id;
  final String name;
  final String uom;
  final int price;
  const Product(this.id, this.name, this.uom, this.price);
}

class Customer {
  final String id;
  final String name;
  final String area;
  int balance;
  final int creditLimit;
  Customer(this.id, this.name, this.area, this.balance, this.creditLimit);
}

/// type: 'percent' (line discount) or 'free' (free goods of the same product).
class Promo {
  final String id;
  final String name;
  final String type;
  final String productId;
  final int minQty;
  final int freeQty;
  final int percent;
  const Promo({
    required this.id,
    required this.name,
    required this.type,
    required this.productId,
    required this.minQty,
    this.freeQty = 0,
    this.percent = 0,
  });
}

class DocLine {
  final String productId;
  final int qty;
  final int price;
  final bool free;
  final int discount;
  const DocLine({
    required this.productId,
    required this.qty,
    required this.price,
    this.free = false,
    this.discount = 0,
  });

  int get total => free ? 0 : qty * price - discount;

  Map<String, dynamic> toJson() => {
        'p': productId,
        'q': qty,
        'pr': price,
        'f': free,
        'd': discount,
      };

  factory DocLine.fromJson(Map<String, dynamic> j) => DocLine(
        productId: j['p'] as String,
        qty: j['q'] as int,
        price: j['pr'] as int,
        free: j['f'] as bool,
        discount: j['d'] as int,
      );
}

List<DocLine> linesFromJson(dynamic v) => (v as List)
    .map((e) => DocLine.fromJson(e as Map<String, dynamic>))
    .toList();

class Invoice {
  final String no;
  final String customerId;
  final DateTime time;
  final List<DocLine> lines;
  final int subtotal;
  final int discount;
  final int total;
  final int paid;
  bool synced;
  Invoice({
    required this.no,
    required this.customerId,
    required this.time,
    required this.lines,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.paid,
    this.synced = false,
  });

  int get unpaid => total - paid;

  Map<String, dynamic> toJson() => {
        'no': no,
        'c': customerId,
        't': time.toIso8601String(),
        'l': lines.map((e) => e.toJson()).toList(),
        'sub': subtotal,
        'disc': discount,
        'tot': total,
        'paid': paid,
        's': synced,
      };

  factory Invoice.fromJson(Map<String, dynamic> j) => Invoice(
        no: j['no'] as String,
        customerId: j['c'] as String,
        time: DateTime.parse(j['t'] as String),
        lines: linesFromJson(j['l']),
        subtotal: j['sub'] as int,
        discount: j['disc'] as int,
        total: j['tot'] as int,
        paid: j['paid'] as int,
        synced: j['s'] as bool,
      );
}

class Payment {
  final String no;
  final String customerId;
  final int amount;
  final DateTime time;
  final String by;
  bool synced;
  Payment({
    required this.no,
    required this.customerId,
    required this.amount,
    required this.time,
    this.by = 'u1',
    this.synced = false,
  });

  Map<String, dynamic> toJson() => {
        'no': no,
        'c': customerId,
        'a': amount,
        't': time.toIso8601String(),
        'u': by,
        's': synced,
      };

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
        no: j['no'] as String,
        customerId: j['c'] as String,
        amount: j['a'] as int,
        time: DateTime.parse(j['t'] as String),
        by: (j['u'] as String?) ?? 'u1',
        synced: j['s'] as bool,
      );
}

class ReturnDoc {
  final String no;
  final String customerId;
  final List<DocLine> lines;
  final int total;
  final bool damaged;
  final DateTime time;
  bool synced;
  ReturnDoc({
    required this.no,
    required this.customerId,
    required this.lines,
    required this.total,
    required this.damaged,
    required this.time,
    this.synced = false,
  });

  Map<String, dynamic> toJson() => {
        'no': no,
        'c': customerId,
        'l': lines.map((e) => e.toJson()).toList(),
        'tot': total,
        'dm': damaged,
        't': time.toIso8601String(),
        's': synced,
      };

  factory ReturnDoc.fromJson(Map<String, dynamic> j) => ReturnDoc(
        no: j['no'] as String,
        customerId: j['c'] as String,
        lines: linesFromJson(j['l']),
        total: j['tot'] as int,
        damaged: j['dm'] as bool,
        time: DateTime.parse(j['t'] as String),
        synced: j['s'] as bool,
      );
}

/// status: 'pending' (waiting for the sales admin) -> 'approved' ->
/// 'prepared' (picked in the warehouse) -> 'delivered'.
class PreOrder {
  final String no;
  final String customerId;
  final List<DocLine> lines;
  final int total;
  String status;
  final String delivery;
  int paidOnDelivery;
  final DateTime time;
  bool synced;
  PreOrder({
    required this.no,
    required this.customerId,
    required this.lines,
    required this.total,
    required this.status,
    required this.delivery,
    required this.time,
    this.paidOnDelivery = 0,
    this.synced = false,
  });

  Map<String, dynamic> toJson() => {
        'no': no,
        'c': customerId,
        'l': lines.map((e) => e.toJson()).toList(),
        'tot': total,
        'st': status,
        'dl': delivery,
        't': time.toIso8601String(),
        'pd': paidOnDelivery,
        's': synced,
      };

  factory PreOrder.fromJson(Map<String, dynamic> j) => PreOrder(
        no: j['no'] as String,
        customerId: j['c'] as String,
        lines: linesFromJson(j['l']),
        total: j['tot'] as int,
        status: j['st'] as String,
        delivery: j['dl'] as String,
        time: DateTime.parse(j['t'] as String),
        paidOnDelivery: (j['pd'] as int?) ?? 0,
        synced: j['s'] as bool,
      );
}

/// A van load. The rep asks for quantities ('requested'), the warehouse
/// prepares what it can ('ready'), then the rep counts and receives it.
class LoadOrder {
  final String no;
  final Map<String, int> requested;
  Map<String, int> approved;
  String status;
  final DateTime time;
  LoadOrder(this.no, this.requested, this.approved, this.status, this.time);

  bool get isReady => status == 'ready';

  Map<String, dynamic> toJson() => {
        'no': no,
        'r': requested,
        'a': approved,
        'st': status,
        't': time.toIso8601String(),
      };

  static Map<String, int> _ints(dynamic m) =>
      (m as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int));

  factory LoadOrder.fromJson(Map<String, dynamic> j) => LoadOrder(
        j['no'] as String,
        _ints(j['r']),
        _ints(j['a']),
        j['st'] as String,
        DateTime.parse(j['t'] as String),
      );
}

/// Result of pricing a basket: lines (with promo discounts and free goods) and totals.
class Calc {
  final List<DocLine> lines;
  final int subtotal;
  final int promoDiscount;
  final int manualDiscount;
  final int total;
  final List<String> promoNotes;
  const Calc(this.lines, this.subtotal, this.promoDiscount, this.manualDiscount,
      this.total, this.promoNotes);

  int get units => lines.fold<int>(0, (a, l) => a + l.qty);
  bool get isEmpty => lines.isEmpty;
}

class Settlement {
  final int expectedCash;
  final int deliveredCash;
  final Map<String, int> stockDiff;
  const Settlement(this.expectedCash, this.deliveredCash, this.stockDiff);
  int get cashDiff => deliveredCash - expectedCash;
}
