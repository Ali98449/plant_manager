import 'dart:async';
import 'dart:convert';

import 'package:plant_manager/main.dart';
import 'package:plant_manager/models/plant.dart';
import 'package:plant_manager/services/plant_repository.dart';
import 'package:plant_manager/state/plant_store.dart';
import 'package:plant_manager/state/settings_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

PlantStore storeWith(Future<http.Response> Function(http.Request) handler) {
  return PlantStore(
    PlantRepository(client: MockClient(handler), baseUrl: 'http://test'),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Plant survives a toJson / fromJson round trip', () {
    const plant = Plant(id: '1', name: 'Basil', location: 'Kitchen', waterDays: 2);
    final copy = Plant.fromJson(plant.toJson());

    expect(copy.id, '1');
    expect(copy.name, 'Basil');
    expect(copy.waterDays, 2);
    expect(copy.isIndoor, false);
  });

  test('PlantStore stays correct after create, update and delete', () async {
    final store = storeWith((request) async {
      if (request.method == 'DELETE') return http.Response('', 204);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final status = request.method == 'POST' ? 201 : 200;
      return http.Response(jsonEncode({...body, 'id': '1'}), status);
    });

    await store.add(const Plant(name: 'A', location: 'B', waterDays: 3));
    expect(store.plants.single.name, 'A');

    await store.update(
      const Plant(id: '1', name: 'C', location: 'B', waterDays: 3),
    );
    expect(store.byId('1')!.name, 'C');

    await store.delete('1');
    expect(store.plants, isEmpty);
  });

  test('Sort order is saved and read back', () async {
    await SettingsStore().setSortOrder(SortOrder.waterDays);
    final settings = SettingsStore();
    await settings.load();

    expect(settings.sortOrder, SortOrder.waterDays);
  });

  testWidgets('shows loading, then the empty state', (tester) async {
    final response = Completer<http.Response>();
    final store = storeWith((_) => response.future)..load();

    await tester.pumpWidget(PlantApp(plants: store, settings: SettingsStore()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete(http.Response('[]', 200));
    await tester.pumpAndSettle();
    expect(find.text('No plants yet. Tap + to add one.'), findsOneWidget);
  });

  testWidgets('shows an error, and Retry loads the list', (tester) async {
    var calls = 0;
    final store = storeWith((_) async {
      calls++;
      return calls == 1
          ? http.Response('', 500)
          : http.Response('[]', 200);
    })..load();

    await tester.pumpWidget(PlantApp(plants: store, settings: SettingsStore()));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No plants yet. Tap + to add one.'), findsOneWidget);
  });
}
