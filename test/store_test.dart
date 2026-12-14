import 'package:field_sales/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppStore> fresh() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final s = AppStore();
  await s.load();
  return s;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('cash van: request, prepare, receive, sell, collect, close', () async {
    final s = await fresh();
    s.loginAs('u1');
    expect(s.isVan, isTrue);
    expect(s.dayOpen, isFalse);
    s.startDay(odometer: 45210);
    expect(s.dayOpen, isTrue);
    expect(s.odometer, 45210);

    // request -> one open request at a time
    expect(s.requestLoad({'p1': 40, 'p2': 0}), isNull);
    expect(s.loadOrder!.status, 'requested');
    expect(s.loadOrder!.requested, {'p1': 40});
    expect(s.requestLoad({'p2': 5}), isNotNull);

    // nothing moves until the warehouse prepares and the rep receives
    final vanBefore = s.stockOf('p1');
    final whBefore = s.whStock['p1']!;
    s.confirmLoad({'p1': 40});
    expect(s.stockOf('p1'), vanBefore);

    s.loginAs('u3');
    expect(s.isWarehouse, isTrue);
    expect(s.prepareLoad({'p1': 99999}), isNotNull);
    expect(s.prepareLoad({'p1': 38}), isNull);
    expect(s.loadOrder!.isReady, isTrue);
    expect(s.whStock['p1'], whBefore);

    s.loginAs('u1');
    s.confirmLoad({'p1': 38});
    expect(s.stockOf('p1'), vanBefore + 38);
    expect(s.whStock['p1'], whBefore - 38);
    expect(s.loadOrder, isNull);

    // sale: 5 x 3000, half paid
    final c = s.customer('c1');
    final k = s.calc({'p1': 5}, fromVan: true);
    expect(k.total, 15000);
    expect(s.creditBlock(c, 8000), isNull);
    s.saveInvoice(c, k, 7000);
    expect(s.stockOf('p1'), vanBefore + 33);
    expect(c.balance, 8000);
    expect(s.cashInHand, 7000);

    // cash-only customer cannot buy on credit
    expect(s.creditBlock(s.customer('c8'), 1000), isNotNull);

    // debt collection
    expect(s.debtors.first.id, 'c4');
    s.collect(s.customer('c4'), 100000);
    expect(s.customer('c4').balance, 240000);
    expect(s.cashInHand, 107000);
    expect(s.collectedToday, 100000);

    final r = s.closeDay(107000, {'p1': vanBefore + 32});
    expect(r.cashDiff, 0);
    expect(r.stockDiff, {'p1': -1});
    expect(s.dayOpen, isFalse);
    expect(s.cashInHand, 0);
    expect(s.invoices, isEmpty);
    expect(s.lastSettlement, isNotNull);
  });

  test('pre-sales: order, approval, preparation, delivery, debt', () async {
    final s = await fresh();
    s.loginAs('u2');
    expect(s.isPresales, isTrue);
    expect(s.mode, 1);
    s.startDay();

    // within the limit -> approved; over the limit -> waits for approval
    final ok = s.saveOrder(
        s.customer('c1'), s.calc({'p2': 10}, fromVan: false), 'غداً');
    expect(ok.status, 'approved');
    expect(ok.total, 33250); // 10 x 3500 less the 5% promo
    final big = s.saveOrder(
        s.customer('c2'), s.calc({'p5': 30}, fromVan: false), 'غداً');
    expect(big.status, 'pending');
    expect(s.ordersToday.length, 2);
    // taking an order moves neither stock nor money
    expect(s.customer('c1').balance, 0);
    expect(s.cashInHand, 0);

    s.loginAs('u3');
    expect(s.prepareOrder(big), isNotNull);
    s.approveOrder(big);
    expect(big.status, 'approved');

    final wh = s.whStock['p2']!;
    expect(s.deliverOrder(ok, 0), isNotNull); // not prepared yet
    expect(s.prepareOrder(ok), isNull);
    expect(s.whStock['p2'], wh - 10);
    expect(s.deliverOrder(ok, 20000), isNull);
    expect(ok.status, 'delivered');
    expect(s.customer('c1').balance, 13250);
    expect(s.cashInHand, 20000);
    expect(s.handOverCash(), 20000);
    expect(s.cashInHand, 0);

    // more than the warehouse holds cannot be prepared
    expect(s.prepareOrder(big), isNull); // 30 of 75
    final huge = s.saveOrder(
        s.customer('c3'), s.calc({'p3': 500}, fromVan: false), 'غداً');
    s.approveOrder(huge);
    expect(s.prepareOrder(huge), isNotNull);

    // the pre-sales rep collects the debt left by the delivery
    s.loginAs('u2');
    expect(s.dayOpen, isTrue);
    s.collect(s.customer('c1'), 13250);
    expect(s.customer('c1').balance, 0);
    expect(s.cashInHand, 13250);
    final r = s.closeDay(13250, {});
    expect(r.cashDiff, 0);
    expect(r.stockDiff, isEmpty);
    expect(s.orders.length, 4); // orders stay in the pipeline
  });

  test('cash-only customer pays in full on delivery', () async {
    final s = await fresh();
    s.loginAs('u2');
    s.startDay();
    final o = s.saveOrder(
        s.customer('c8'), s.calc({'p4': 4}, fromVan: false), 'غداً');
    expect(o.status, 'approved');
    s.loginAs('u3');
    expect(s.prepareOrder(o), isNull);
    expect(s.deliverOrder(o, 5000), isNotNull);
    expect(s.deliverOrder(o, 10000), isNull);
    expect(s.customer('c8').balance, 0);
  });

  test('each account keeps its own day, cash and visits', () async {
    final s = await fresh();
    s.loginAs('u1');
    s.startDay();
    s.collect(s.customer('c2'), 25000);
    expect(s.visitsDone, 1);
    s.loginAs('u2');
    expect(s.dayOpen, isFalse);
    expect(s.cashInHand, 0);
    expect(s.visitsDone, 0);
    expect(s.myPayments, isEmpty);
    s.loginAs('u1');
    expect(s.dayOpen, isTrue);
    expect(s.cashInHand, 25000);
    expect(s.myPayments.length, 1);
  });

  test('state survives an app restart', () async {
    final s = await fresh();
    s.loginAs('u1');
    s.startDay(odometer: 100);
    s.requestLoad({'p3': 12});
    s.collect(s.customer('c6'), 10000);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final again = AppStore();
    await again.load();
    expect(again.loggedIn, isTrue);
    expect(again.userId, 'u1');
    expect(again.dayOpen, isTrue);
    expect(again.odometer, 100);
    expect(again.cashInHand, 10000);
    expect(again.loadOrder!.requested, {'p3': 12});
    expect(again.loadOrder!.status, 'requested');
    expect(again.customer('c6').balance, 50000);
    expect(again.orders.single.no, 'SO-00056');
    expect(again.visitsDone, 1);
  });
}
