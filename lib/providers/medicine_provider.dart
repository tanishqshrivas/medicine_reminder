import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/medicine.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class MedicineProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final NotificationService _notificationService = NotificationService();
  final Uuid _uuid = const Uuid();

  List<Medicine> _medicines = [];
  List<Medicine> get medicines => _medicines;
  
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  Future<void> initialize() async {
    await _storageService.init();
    await _notificationService.init(); // Initialize notifications
    _medicines = _storageService.getMedicines();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addMedicine({
    required String name,
    required String dosage,
    required DateTime time,
  }) async {
    final String id = _uuid.v4();
    final int notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final newMedicine = Medicine(
      id: id,
      name: name,
      dosage: dosage,
      time: time,
      notificationId: notificationId,
    );

    await _storageService.addMedicine(newMedicine);
    await _notificationService.scheduleNotification(
      id: notificationId,
      title: 'Medicine Time!',
      body: 'Time to take $name ($dosage)',
      scheduledTime: time,
    );

    _medicines = _storageService.getMedicines();
    notifyListeners();
  }

  Future<void> deleteMedicine(String id) async {
    final medicine = _medicines.firstWhere((element) => element.id == id);
    await _notificationService.cancelNotification(medicine.notificationId);
    await _storageService.deleteMedicine(id);
    _medicines = _storageService.getMedicines();
    notifyListeners();
  }
}
