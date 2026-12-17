import 'package:flutter/material.dart';

import '../models/plant.dart';
import '../state/scopes.dart';
import '../state/settings_store.dart';
import 'app_drawer.dart';
import 'plant_detail_screen.dart';
import 'plant_form_screen.dart';

class PlantListScreen extends StatelessWidget {
  const PlantListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = PlantScope.of(context);
    final order = SettingsScope.of(context).sortOrder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Plants'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: store.load,
          ),
        ],
      ),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add plant',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PlantFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<void>(
        future: store.loading,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 8),
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: store.load,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          final plants = [...store.plants]..sort(
              (a, b) => order == SortOrder.waterDays
                  ? a.waterDays.compareTo(b.waterDays)
                  : a.name.toLowerCase().compareTo(b.name.toLowerCase()),
            );
          if (plants.isEmpty) {
            return const Center(child: Text('No plants yet. Tap + to add one.'));
          }
          return ListView.builder(
            itemCount: plants.length,
            itemBuilder: (context, index) => _PlantTile(plant: plants[index]),
          );
        },
      ),
    );
  }
}

class _PlantTile extends StatelessWidget {
  const _PlantTile({required this.plant});

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(plant.isIndoor ? Icons.home : Icons.wb_sunny),
      title: Text(plant.name),
      subtitle: Text('${plant.location} • every ${plant.waterDays} days'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PlantDetailScreen(plantId: plant.id!)),
      ),
    );
  }
}
