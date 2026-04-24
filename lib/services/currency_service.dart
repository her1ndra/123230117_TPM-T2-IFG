import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class CurrencyService {
  static const String _baseUrl = 'https://api.frankfurter.app/latest?from=IDR';

  Future<Map<String, dynamic>> fetchRates() async {
    try {
      final response = await http
          .get(Uri.parse(_baseUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Map<String, dynamic>.from(data['rates']);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on SocketException {
      throw Exception('Tidak ada koneksi internet. Periksa WiFi/data kamu.');
    } on HttpException {
      throw Exception('Tidak dapat terhubung ke server.');
    } on FormatException {
      throw Exception('Format data dari server tidak valid.');
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  Future<double> convert({
    required double amount,
    required String targetCurrency,
  }) async {
    final rates = await fetchRates();
    if (!rates.containsKey(targetCurrency)) {
      throw Exception('Mata uang $targetCurrency tidak tersedia.');
    }
    final double rate = (rates[targetCurrency] as num).toDouble();
    return amount * rate;
  }
}
