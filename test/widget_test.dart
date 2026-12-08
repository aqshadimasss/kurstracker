import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/app/models/kurs_model.dart';

void main() {
  test('KursResponse.fromJson parses Frankfurter API payload', () {
    final json = <String, dynamic>{
      'amount': 1.0,
      'base': 'USD',
      'date': '2026-12-03',
      'rates': <String, dynamic>{
        'IDR': 15850.5,
        'JPY': 150.2,
      },
    };

    final model = KursResponse.fromJson(json);

    expect(model.base, 'USD');
    expect(model.date, '2026-12-03');
    expect(model.rates['IDR'], 15850.5);
    expect(model.rates['JPY'], 150.2);
  });
}
