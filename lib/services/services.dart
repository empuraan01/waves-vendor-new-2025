import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:waves_vendor/models/transaction.dart';

import '../secrets/secrets.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TransactionManager extends ChangeNotifier {
  List<Transaction> _transactions = [];
  Map<String, int> _vendorTotals = {};
  Map<String, int> _transactionCounts = {};
  bool _isCalculating = false;
  bool _hasError = false;
  String? _errorMessage;
  DateTime? _lastUpdate;

  List<Transaction> get transactions => List.unmodifiable(_transactions);
  Map<String, int> get vendorTotals => Map.unmodifiable(_vendorTotals);
  Map<String, int> get transactionCounts =>
      Map.unmodifiable(_transactionCounts);
  bool get isCalculating => _isCalculating;
  bool get hasError => _hasError;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdate => _lastUpdate;

  Future<void> updateTransactions(List<Transaction> newTransactions) async {
    if (_isCalculating) return;

    _isCalculating = true;
    _hasError = false;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _calculateInIsolate(newTransactions);

      _transactions = List.from(newTransactions);
      _vendorTotals = result['totals'] as Map<String, int>;
      _transactionCounts = result['counts'] as Map<String, int>;
      _lastUpdate = DateTime.now();
    } catch (e) {
      _hasError = true;
      _errorMessage = e.toString();
    } finally {
      _isCalculating = false;
      notifyListeners();
    }
  }

  Future<void> addNewTransactions(List<Transaction> newTransactions) async {
    if (_isCalculating) return;

    _isCalculating = true;
    notifyListeners();

    try {
      Set<String> existingIds = _transactions.map((t) => t.id).toSet();
      List<Transaction> actuallyNew =
          newTransactions.where((t) => !existingIds.contains(t.id)).toList();

      if (actuallyNew.isEmpty) return;

      List<Transaction> updatedTransactions = [
        ..._transactions,
        ...actuallyNew
      ];
      Map<String, int> updatedTotals = Map.from(_vendorTotals);
      Map<String, int> updatedCounts = Map.from(_transactionCounts);

      for (Transaction transaction in actuallyNew) {
        updatedTotals[transaction.vendor] =
            (updatedTotals[transaction.vendor] ?? 0) + transaction.amount;
        updatedCounts[transaction.vendor] =
            (updatedCounts[transaction.vendor] ?? 0) + 1;
      }

      _transactions = updatedTransactions;
      _vendorTotals = updatedTotals;
      _transactionCounts = updatedCounts;
      _lastUpdate = DateTime.now();
    } catch (e) {
      _hasError = true;
      _errorMessage = e.toString();
    } finally {
      _isCalculating = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> _calculateInIsolate(
      List<Transaction> transactions) async {
    if (transactions.length < 100) {
      return _calculateTotals(transactions);
    }
    return await compute(_calculateTotals, transactions);
  }

  static Map<String, dynamic> _calculateTotals(List<Transaction> transactions) {
    Map<String, int> totals = {};
    Map<String, int> counts = {};

    for (Transaction transaction in transactions) {
      totals[transaction.vendor] =
          (totals[transaction.vendor] ?? 0) + transaction.amount;
      counts[transaction.vendor] = (counts[transaction.vendor] ?? 0) + 1;
    }

    return {
      'totals': totals,
      'counts': counts,
    };
  }

  void clearData() {
    _transactions.clear();
    _vendorTotals.clear();
    _transactionCounts.clear();
    _hasError = false;
    _errorMessage = null;
    _lastUpdate = null;
    notifyListeners();
  }

  int getVendorTotal(String vendor) => _vendorTotals[vendor] ?? 0;
  int getVendorTransactionCount(String vendor) =>
      _transactionCounts[vendor] ?? 0;
}

class Services {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String? token;

  Future<List> auth(String token) async {
    try {
      final response = await http.post(
        Uri.parse('$paymentapi/auth/login'),
        headers: <String, String>{
          'Content-Type': 'application/json',
        },
        body: jsonEncode(<String, String>{
          'token': token,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        String? returnedToken = responseBody['accessToken'];

        if (returnedToken != null) {
          await _storage.write(key: 'access_token', value: returnedToken);
          await _storage.write(
              key: 'refresh_token', value: responseBody['refreshToken']);
          return ['vendor', returnedToken];
        } else {
          return ['guest', null];
        }
      } else if (response.statusCode == 403) {
        return ['guest', null];
      } else {
        throw Exception('Failed to authenticate');
      }
    } on SocketException {
      throw Exception('Kindly check your network connection.');
    } catch (_) {
      throw Exception('Failed to authenticate.');
    }
  }

  Future<void> getRefreshToken() async {
    try {
      String? refreshToken = await _storage.read(key: 'refresh_token');

      final response = await http.post(
        Uri.parse('$paymentapi/auth/refresh'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({'refreshToken': refreshToken}),
      );

      if (response.statusCode == 200) {
        token = jsonDecode(response.body)['accessToken'];
        await _storage.write(key: 'access_token', value: token);
      } else {
        throw Exception(
            'Session Expired. Kindly logout and login again with your BITSMail.');
      }
    } on SocketException {
      throw Exception('Kindly check your network connection.');
    } catch (_) {
      throw Exception('Please try again.');
    }
  }

  Future<List<Transaction>> transactions() async {
    token = await _storage.read(key: 'access_token');
    final response = await http.get(
      Uri.parse('$paymentapi/vendor/transactions'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    print(response.statusCode);
    print(response.body);

    if (response.statusCode == 200) {
      List<dynamic> jsonData = json.decode(response.body);
      print(jsonData);

      return jsonData.map((json) => Transaction.fromJson(json)).toList();
    } else if (response.statusCode == 401) {
      await getRefreshToken();
      return transactions();
    } else if (response.statusCode == 403) {
      throw Exception('Please sign in with your registered vendor account.');
    } else {
      throw Exception('Failed to fetch transactions');
    }
  }
}
