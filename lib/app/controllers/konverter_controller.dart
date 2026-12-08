import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'kurs_controller.dart';

class KonverterController extends GetxController {
  final KursController _kursController = Get.find<KursController>();

  late final TextEditingController amountController;

  final RxString amountText = '1'.obs;
  final RxString fromCurrency = 'USD'.obs;
  final RxString toCurrency = 'IDR'.obs;

  @override
  void onInit() {
    super.onInit();
    amountController = TextEditingController(text: '1');
    fromCurrency.value = _kursController.baseCurrency.value;
    if (_kursController.baseCurrency.value == 'IDR') {
      toCurrency.value = 'USD';
    } else {
      toCurrency.value = 'IDR';
    }
  }

  void onAmountChanged(String value) {
    amountText.value = value;
  }

  void setFromCurrency(String code) {
    fromCurrency.value = code;
  }

  void setToCurrency(String code) {
    toCurrency.value = code;
  }

  void swapCurrencies() {
    final temp = fromCurrency.value;
    fromCurrency.value = toCurrency.value;
    toCurrency.value = temp;
  }

  List<String> get availableCurrencies {
    final codes = <String>{
      _kursController.baseCurrency.value,
      ..._kursController.rates.keys,
    };
    final list = codes.toList()..sort();
    return list;
  }

  double get parsedAmount {
    final normalized = amountText.value.replaceAll(',', '.').trim();
    return double.tryParse(normalized) ?? 0.0;
  }

  double? get convertedAmount {
    final rates = _kursController.rates;
    final base = _kursController.baseCurrency.value;
    if (rates.isEmpty) return null;

    final from = fromCurrency.value;
    final to = toCurrency.value;

    final double? fromRate = from == base ? 1.0 : rates[from];
    final double? toRate = to == base ? 1.0 : rates[to];

    if (fromRate == null || toRate == null || fromRate == 0) {
      return null;
    }

    return parsedAmount * (toRate / fromRate);
  }

  double? get unitRate {
    final rates = _kursController.rates;
    final base = _kursController.baseCurrency.value;
    if (rates.isEmpty) return null;

    final from = fromCurrency.value;
    final to = toCurrency.value;

    final double? fromRate = from == base ? 1.0 : rates[from];
    final double? toRate = to == base ? 1.0 : rates[to];

    if (fromRate == null || toRate == null || fromRate == 0) {
      return null;
    }

    return toRate / fromRate;
  }

  String getCurrencyName(String code) {
    return _kursController.currencies[code] ?? code;
  }

  @override
  void onClose() {
    amountController.dispose();
    super.onClose();
  }
}
