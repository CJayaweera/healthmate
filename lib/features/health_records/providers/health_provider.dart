import 'package:flutter/material.dart';
import '../models/health_record.dart';
import '../db/health_db.dart';

class HealthProvider extends ChangeNotifier {
  final List<HealthRecord> _records = [];
  bool loading = false;

  List<HealthRecord> get records => List.unmodifiable(_records);

  Future loadAll({String? date}) async {
    loading = true;
    notifyListeners();
    final items = await HealthDb.instance.readAll(dateFilter: date);
    _records.clear();
    _records.addAll(items);
    loading = false;
    notifyListeners();
  }

  Future addRecord(HealthRecord record) async {
    await HealthDb.instance.create(record);
    await loadAll();
  }

  Future updateRecord(HealthRecord r) async {
    await HealthDb.instance.update(r);
    await loadAll();
  }

  Future deleteRecord(int id) async {
    await HealthDb.instance.delete(id);
    await loadAll();
  }

  int totalWaterForDate(String date) {
    final rec = _records.firstWhere((r) => r.date == date,
        orElse: () =>
            HealthRecord(date: date, steps: 0, calories: 0, water: 0));
    return rec.water;
  }
}
