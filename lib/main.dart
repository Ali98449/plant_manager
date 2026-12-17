import 'package:flutter/material.dart';

import 'screens/plant_list_screen.dart';
import 'services/plant_repository.dart';
import 'state/plant_store.dart';
import 'state/scopes.dart';
import 'state/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsStore();
  await settings.load();
  final plants = PlantStore(PlantRepository())..load();
  runApp(PlantApp(plants: plants, settings: settings));
}

class PlantApp extends StatelessWidget {
  const PlantApp({super.key, required this.plants, required this.settings});

  final PlantStore plants;
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    // The scopes are above MaterialApp so pushed screens can reach them.
    return SettingsScope(
      settings: settings,
      child: PlantScope(
        store: plants,
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) => MaterialApp(
            title: 'My Plants',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(colorSchemeSeed: Colors.green),
            darkTheme: ThemeData(
              colorSchemeSeed: Colors.green,
              brightness: Brightness.dark,
            ),
            themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const PlantListScreen(),
          ),
        ),
      ),
    );
  }
}
