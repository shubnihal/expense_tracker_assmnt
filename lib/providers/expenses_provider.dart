import 'dart:convert';
import 'package:assignment_task/helpers/db_helpers.dart';
import 'package:assignment_task/services/currency_services.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ExpensesProvider with ChangeNotifier {
  double _totalAmount = 0.0;
  double get totalAmount => _totalAmount;
  List<Map<String, dynamic>> _exp = [];

  // List<Map<String, dynamic>> getExp => _exp;

  List<Map<String, dynamic>> get exp => _exp;

  final DBHelper _dbHelper = DBHelper();

  ExpensesProvider() {
    loadExpenses();

    Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> result,
    ) {
      if (!result.contains(ConnectivityResult.none)) {
        syncDataToServer();
      }
    });
  }

  Future<void> loadExpenses() async {
    _exp = await _dbHelper.getAllData();
    notifyListeners();
  }

  Future<void> addExpenses(
    String title,
    double amount,
    String currency,
    String category,
  ) async {
    await _dbHelper.insert({
      'title': title,
      'amount': amount,
      'currency': currency,
      'category': category,
      'sync_status': 1,
    });
    await loadExpenses();
    syncDataToServer();
  }

  Future<void> deleteExpense(int id) async {
    await _dbHelper.delete(id);
    await loadExpenses();
  }

  Future<void> updateExpense(
    int id,
    String title,
    double amount,
    String currency,
    String category,
  ) async {
    await _dbHelper.update(id, {
      'title': title,
      'amount': amount,
      'currency': currency,
      'category': category,
      'sync_status': 1,
    });
    await loadExpenses();
    syncDataToServer();
  }

  Future<void> syncDataToServer() async {
    var unsync = await _dbHelper.getOfflineData();
    if (unsync.isEmpty) return;
    for (var item in unsync) {
      try {
        final response = await http.post(
          Uri.parse('https://jsonplaceholder.typicode.com/posts'),
          body: json.encode(item),
        );

        if (response.statusCode == 201) {
          await _dbHelper.markedAsUploaded(item['id']);
          print("Thiss is synced to db ${item['id']}");
        }
      } catch (e) {
        throw Exception(e.toString());
      }
    }
    loadExpenses();
  }

  Future<void> calculateTotal() async {
    final rates = await CurrencyServices.getExchangeRates();

    _totalAmount = 0.0;
    for (var expense in _exp) {
      double amount = expense['amount'] as double;
      String currency = expense['currency'] as String;
      double rate = rates['rates'][currency] ?? 1.0;
      _totalAmount += amount * rate;
    }
    _totalAmount = double.parse(_totalAmount.toStringAsFixed(2));
    notifyListeners();
  }
}
