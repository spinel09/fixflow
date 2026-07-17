import 'package:fixflow/data/app_store.dart';
import 'package:fixflow/main.dart';
import 'package:fixflow/models/repair.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = AppStore();
    await store.load();
  });

  testWidgets('le tableau de bord affiche les données de démonstration', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(FixFlowApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('FixFlow'), findsOneWidget);
    expect(find.text('Bonjour, Alex 👋'), findsOneWidget);
    expect(find.text('En cours'), findsOneWidget);
    expect(find.text('iPhone 13'), findsOneWidget);
  });

  testWidgets('la navigation mobile ouvre la page clients', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(FixFlowApp(store: store));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    final clients = find.text('Clients');
    expect(clients, findsOneWidget);
    await tester.tap(clients);
    await tester.pumpAndSettle();

    expect(find.text('5 clients dans le fichier local'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('le catalogue de stock reste utilisable sur téléphone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(FixFlowApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stock'));
    await tester.pumpAndSettle();

    expect(find.textContaining('12 pièces'), findsOneWidget);
    expect(find.text('iPhone'), findsOneWidget);
    expect(find.text('Samsung'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'un changement de statut ajoute un événement et reste sérialisable',
    () async {
      final repair = store.repairs.first;
      final previousLength = repair.history.length;

      await store.updateStatus(
        repair,
        RepairStatus.ready,
        note: 'Contrôle final réussi.',
      );

      expect(repair.status, RepairStatus.ready);
      expect(repair.history.length, previousLength + 1);
      expect(repair.history.first.note, 'Contrôle final réussi.');
      expect(Repair.fromJson(repair.toJson()).status, RepairStatus.ready);
    },
  );

  test('le total TTC inclut bien la TVA à 20 %', () {
    final repair = store.repairs.first;

    expect(repair.subtotal, repair.partsCost + repair.laborCost);
    expect(repair.vatAmount, closeTo(repair.subtotal * 0.20, 0.001));
    expect(repair.total, closeTo(repair.subtotal * 1.20, 0.001));
  });

  test('le stock est classé par marque, modèle et type de pièce', () {
    final brands = store.stock.map((item) => item.brand).toSet();
    final iphonePart = store.stock.firstWhere(
      (item) => item.brand == 'iPhone' && item.deviceModel == 'iPhone 16 Pro',
    );

    expect(brands, containsAll(['iPhone', 'Samsung', 'Huawei', 'Nokia']));
    expect(iphonePart.partType, isNotEmpty);
    expect(iphonePart.toJson()['deviceModel'], 'iPhone 16 Pro');
  });
}
