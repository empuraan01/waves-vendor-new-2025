import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../secrets/secrets.dart';

class VendorService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  Future<Map<String, dynamic>> vendorLogin(
      {required String googleToken}) async {
    try {
      final response = await http.post(
        Uri.parse('$paymentapi/login/vendor'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'token': googleToken,
        }),
      );

      print("API response: ${response.body}");
      print("API response status: ${response.statusCode}");

      final Map<String, dynamic> data = jsonDecode(response.body);
      String? returnedToken = data['accessToken'];

      if (response.statusCode == 200) {
        await _storage.write(key: 'access_token', value: returnedToken);
        return data;
      } else {
        throw Exception(data['error'] ?? 'Login failed');
      }
    } catch (e) {
      throw Exception('Failed to login: $e');
    }
  }

  Future<Map<String, dynamic>> addVendor({required String name}) async {
    try {
      final response = await http.post(
        Uri.parse('$paymentapi/vendor'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'name': name}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(
            data['message'] ?? data['error'] ?? 'Failed to add vendor');
      }
    } catch (e) {
      throw Exception('Failed to add vendor: $e');
    }
  }

  Future<Map<String, dynamic>> addVendors(
      {required List<Map<String, dynamic>> vendors}) async {
    try {
      final response = await http.post(
        Uri.parse('$paymentapi/vendor/bulk'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(vendors),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        return data;
      } else {
        throw Exception(
            data['message'] ?? data['error'] ?? 'Failed to add vendors');
      }
    } catch (e) {
      throw Exception('Failed to add vendors: $e');
    }
  }

  Future<Map<String, dynamic>> getVendor({required String vendorId}) async {
    try {
      final response = await http.get(
        Uri.parse('$paymentapi/vendor').replace(
          queryParameters: {'vendorId': vendorId},
        ),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(
            data['message'] ?? data['error'] ?? 'Failed to get vendor');
      }
    } catch (e) {
      throw Exception('Failed to get vendor: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getTransactions() async {
    try {
      final response = await http.get(
        Uri.parse('$paymentapi/vendor/transactions'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data);
      } else {
        final data = jsonDecode(response.body);
        throw Exception(
            data['message'] ?? data['error'] ?? 'Failed to get transactions');
      }
    } catch (e) {
      throw Exception('Failed to get transactions: $e');
    }
  }
}
