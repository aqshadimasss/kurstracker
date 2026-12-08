class KursResponse {
  final double amount;
  final String base;
  final String date;
  final Map<String, double> rates;

  KursResponse({
    required this.amount,
    required this.base,
    required this.date,
    required this.rates,
  });

  factory KursResponse.fromJson(Map<String, dynamic> json) {
    final rawRates = json['rates'] as Map<String, dynamic>? ?? {};
    final parsedRates = <String, double>{};
    rawRates.forEach((key, value) {
      if (value is num) {
        parsedRates[key] = value.toDouble();
      }
    });

    return KursResponse(
      amount: (json['amount'] as num?)?.toDouble() ?? 1.0,
      base: json['base'] as String? ?? 'USD',
      date: json['date'] as String? ?? '',
      rates: parsedRates,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'base': base,
      'date': date,
      'rates': rates,
    };
  }
}

class KursHistorisPoint {
  final DateTime date;
  final double rate;

  KursHistorisPoint({
    required this.date,
    required this.rate,
  });
}

class DetailKursArguments {
  final String baseCode;
  final String targetCode;
  final String targetName;
  final double currentRate;
  final String date;

  DetailKursArguments({
    required this.baseCode,
    required this.targetCode,
    required this.targetName,
    required this.currentRate,
    required this.date,
  });
}
