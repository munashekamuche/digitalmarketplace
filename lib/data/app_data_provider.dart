import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/crop.dart';
import '../models/farm.dart';
import '../models/supplier.dart';
import 'database_helper.dart';

class AppDataProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Crop> crops = [];
  List<Supplier> suppliers = [];
  Farm? farm;
  List<Map<String, dynamic>> activity = [];
  bool isLoading = true;
  String? error;

  Future<void> init() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await _db.ensureInitialized();
      await refresh();
    } catch (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    isLoading = true;
    notifyListeners();
    try {
      farm = await _db.getFarm();
      crops = await _db.getCrops();
      suppliers = await _db.getSuppliers(farm: farm);
      activity = await _db.getRecentActivity();
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<String> get districts => AppConstants.districts;
  List<String> get soilTypes => AppConstants.soilTypes;

  List<Crop> searchCrops({String query = '', String category = 'All'}) {
    return crops.where((crop) {
      final matchesQuery = query.isEmpty ||
          crop.name.toLowerCase().contains(query.toLowerCase()) ||
          crop.description.toLowerCase().contains(query.toLowerCase());
      final matchesCategory = category == 'All' || crop.category == category;
      return matchesQuery && matchesCategory;
    }).toList();
  }

  Crop? getCropById(String id) {
    try {
      return crops.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Crop> getRecommendations() {
    if (farm == null) return [];
    return _db.getRecommendations(crops, farm!.district, farm!.soilType);
  }

  Future<List<Supplier>> getSuppliersForCrop(Crop? crop) async {
    return _db.getSuppliers(farm: farm, inputs: crop?.requiredInputs);
  }

  Future<void> saveCrop(Crop crop, {required bool isEditing}) async {
    if (isEditing) {
      await _db.updateCrop(crop);
    } else {
      await _db.insertCrop(crop);
    }
    await refresh();
  }

  Future<void> deleteCrop(String id) async {
    await _db.deleteCrop(id);
    await refresh();
  }

  Future<void> saveSupplier(Supplier supplier, {required bool isEditing}) async {
    if (isEditing) {
      await _db.updateSupplier(supplier);
    } else {
      await _db.insertSupplier(supplier);
    }
    await refresh();
  }

  Future<void> deleteSupplier(String id) async {
    await _db.deleteSupplier(id);
    await refresh();
  }

  Future<void> saveFarm(Farm newFarm) async {
    await _db.saveFarm(newFarm);
    await refresh();
  }

  Future<void> clearFarm() async {
    await _db.deleteFarm();
    await refresh();
  }
}
