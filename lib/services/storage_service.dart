import 'package:hive_flutter/hive_flutter.dart';
import '../models/medicine.dart';

class StorageService {
  static const String _boxName = 'medicines';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(MedicineAdapter());
    await Hive.openBox<Medicine>(_boxName);
  }

  Box<Medicine> get box => Hive.box<Medicine>(_boxName);

  List<Medicine> getMedicines() {
    final meds = box.values.toList();
    meds.sort((a, b) => a.time.compareTo(b.time));
    return meds;
  }

  Future<void> addMedicine(Medicine medicine) async {
    await box.put(medicine.id, medicine);
  }

  Future<void> deleteMedicine(String id) async {
    await box.delete(id);
  }
}
