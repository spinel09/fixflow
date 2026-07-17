import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/client.dart';
import '../models/repair.dart';
import '../models/stock_item.dart';
import 'demo_repairs.dart';

class AppStore extends ChangeNotifier {
  static const _repairsKey = 'fixflow_repairs_v2';
  static const _clientsKey = 'fixflow_clients_v2';
  static const _stockKey = 'fixflow_stock_v3';

  List<Repair> repairs = [];
  List<Client> clients = [];
  List<StockItem> stock = [];
  bool loading = true;
  String? error;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      repairs =
          _decodeList(prefs.getString(_repairsKey), Repair.fromJson) ??
          demoRepairs();
      clients =
          _decodeList(prefs.getString(_clientsKey), Client.fromJson) ??
          demoClients();
      stock =
          _decodeList(prefs.getString(_stockKey), StockItem.fromJson) ??
          demoStock();
      if (!prefs.containsKey(_repairsKey)) await _save();
    } catch (exception) {
      error = 'Impossible de charger les données locales.';
      repairs = demoRepairs();
      clients = demoClients();
      stock = demoStock();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  List<T>? _decodeList<T>(
    String? source,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (source == null) return null;
    return (jsonDecode(source) as List<dynamic>)
        .map((item) => fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(
        _repairsKey,
        jsonEncode(repairs.map((item) => item.toJson()).toList()),
      ),
      prefs.setString(
        _clientsKey,
        jsonEncode(clients.map((item) => item.toJson()).toList()),
      ),
      prefs.setString(
        _stockKey,
        jsonEncode(stock.map((item) => item.toJson()).toList()),
      ),
    ]);
  }

  Future<void> addClient(Client client) async {
    clients.insert(0, client);
    notifyListeners();
    await _save();
  }

  Future<void> addRepair(Repair repair) async {
    repairs.insert(0, repair);
    notifyListeners();
    await _save();
  }

  Future<void> updateStatus(
    Repair repair,
    RepairStatus status, {
    String note = '',
  }) async {
    repair.status = status;
    repair.history.insert(
      0,
      StatusEvent(
        status: status,
        date: DateTime.now(),
        note: note.trim().isEmpty ? 'Statut mis à jour.' : note.trim(),
      ),
    );
    notifyListeners();
    await _save();
  }

  Future<void> updateDiagnosis(Repair repair, String diagnosis) async {
    repair.diagnosis = diagnosis.trim();
    notifyListeners();
    await _save();
  }

  Future<bool> adjustStock(StockItem item, int delta) async {
    if (item.quantity + delta < 0) return false;
    item.quantity += delta;
    notifyListeners();
    await _save();
    return true;
  }

  Future<void> addStockItem(StockItem item) async {
    stock.insert(0, item);
    notifyListeners();
    await _save();
  }

  Future<void> resetDemo() async {
    repairs = demoRepairs();
    clients = demoClients();
    stock = demoStock();
    error = null;
    notifyListeners();
    await _save();
  }
}
