import 'package:flutter/widgets.dart';

import 'plant_store.dart';
import 'settings_store.dart';

/// Gives widgets access to PlantStore and rebuilds them when it changes.
class PlantScope extends InheritedNotifier<PlantStore> {
  const PlantScope({
    super.key,
    required PlantStore store,
    required super.child,
  }) : super(notifier: store);

  static PlantStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlantScope>()!.notifier!;

  /// For initState and callbacks: no rebuild subscription.
  static PlantStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PlantScope>()!.notifier!;
}

class SettingsScope extends InheritedNotifier<SettingsStore> {
  const SettingsScope({
    super.key,
    required SettingsStore settings,
    required super.child,
  }) : super(notifier: settings);

  static SettingsStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;
}
