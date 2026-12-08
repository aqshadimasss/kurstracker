import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../models/kurs_model.dart';

class KursService extends GetxService {
  static const String _baseUrl = 'https://api.frankfurter.dev/v1';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  KursService({http.Client? client}) : _client = client ?? http.Client();

  Future<KursResponse> fetchLatestRates(String base) async {
    final uri = Uri.parse('$_baseUrl/latest?base=$base');
    final response = await _client.get(uri).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil data kurs (HTTP ${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return KursResponse.fromJson(decoded);
  }

  Future<Map<String, String>> fetchCurrencies() async {
    final uri = Uri.parse('$_baseUrl/currencies');
    final response = await _client.get(uri).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil daftar mata uang (HTTP ${response.statusCode})',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value.toString()));
  }

  Future<List<KursHistorisPoint>> fetchHistoricalRates({
    required String base,
    required String target,
    required int days,
  }) async {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: days));
    final formatter = DateFormat('yyyy-MM-dd');
    final startStr = formatter.format(start);
    final endStr = formatter.format(now);

    final uri = Uri.parse(
      '$_baseUrl/$startStr..$endStr?base=$base&symbols=$target',
    );
    final response = await _client.get(uri).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengambil data historis (HTTP ${response.statusCode})',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final rawRates = decoded['rates'] as Map<String, dynamic>? ?? {};

    final points = <KursHistorisPoint>[];
    rawRates.forEach((dateStr, value) {
      if (value is Map<String, dynamic>) {
        final rateVal = value[target];
        if (rateVal is num) {
          final parsedDate = DateTime.tryParse(dateStr);
          if (parsedDate != null) {
            points.add(
              KursHistorisPoint(
                date: parsedDate,
                rate: rateVal.toDouble(),
              ),
            );
          }
        }
      }
    });

    points.sort((a, b) => a.date.compareTo(b.date));
    return points;
  }

  @override
  void onClose() {
    _client.close();
    super.onClose();
  }
}
