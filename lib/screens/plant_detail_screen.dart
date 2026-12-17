import 'package:flutter/material.dart';

import '../models/plant.dart';
import '../state/scopes.dart';
import 'plant_form_screen.dart';

class PlantDetailScreen extends StatefulWidget {
  const PlantDetailScreen({super.key, required this.plantId});

  final String plantId;

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  late Future<void> _request;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _request = _fetch();
  }

  // GET one: fetch the latest version of this plant.
  Future<void> _fetch() => PlantScope.read(context).refreshOne(widget.plantId);

  Future<void> _delete(Plant plant) async {
    final store = PlantScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete plant?'),
        content: Text('"${plant.name}" will be deleted permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      await store.delete(plant.id!);
      if (mounted) navigator.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plant = PlantScope.of(context).byId(widget.plantId);

    return Scaffold(
      appBar: AppBar(title: const Text('Plant details')),
      body: FutureBuilder<void>(
        future: _request,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done || _deleting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snapshot.error}'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => setState(() {
                      _request = _fetch();
                    }),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (plant == null) {
            return const Center(child: Text('This plant no longer exists.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(plant.name,
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              Text('Location: ${plant.location}'),
              Text('Water every ${plant.waterDays} days'),
              Text('Type: ${plant.isIndoor ? 'Indoor' : 'Outdoor'}'),
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: const Icon(Icons.edit),
                label: const Text('Edit'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PlantFormScreen(plant: plant),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.delete),
                label: const Text('Delete'),
                onPressed: () => _delete(plant),
              ),
            ],
          );
        },
      ),
    );
  }
}
