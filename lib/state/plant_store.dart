import 'package:flutter/foundation.dart';

import '../models/plant.dart';
import '../services/plant_repository.dart';

/// Shared state: every screen reads the plants from here.
class PlantStore extends ChangeNotifier {
  PlantStore(this._repository);

  final PlantRepository _repository;
  List<Plant> _plants = [];
  Future<void>? _loading;

  List<Plant> get plants => List.unmodifiable(_plants);
  Future<void>? get loading => _loading;

  Plant? byId(String id) {
    for (final plant in _plants) {
      if (plant.id == id) return plant;
    }
    return null;
  }

  void load() {
    final future = _fetchAll();
    // FutureBuilder shows the error; this avoids an "unhandled" report
    // if the request fails before the first frame is built.
    future.ignore();
    _loading = future;
    notifyListeners();
  }

  Future<void> _fetchAll() async {
    _plants = await _repository.getAll();
    notifyListeners();
  }

  Future<void> refreshOne(String id) async {
    _replace(await _repository.getOne(id));
  }

  Future<void> add(Plant plant) async {
    final created = await _repository.create(plant);
    _plants = [..._plants, created];
    notifyListeners();
  }

  Future<void> update(Plant plant) async {
    _replace(await _repository.update(plant));
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    _plants = _plants.where((b) => b.id != id).toList();
    notifyListeners();
  }

  void _replace(Plant plant) {
    _plants = [for (final b in _plants) b.id == plant.id ? plant : b];
    notifyListeners();
  }
}
