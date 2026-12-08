import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/konverter_controller.dart';
import '../utils/currency_helper.dart';

class KonverterView extends GetView<KonverterController> {
  const KonverterView({super.key});

  String _formatResult(double value, String code) {
    final formatted = NumberFormat('#,##0.##', 'id_ID').format(value);
    final symbol = CurrencyHelper.getSymbol(code);
    if (symbol != null) {
      return '$symbol $formatted';
    }
    return '$formatted $code';
  }

  String _formatUnitRate(double value) {
    if (value >= 100) {
      return NumberFormat('#,##0', 'id_ID').format(value);
    }
    return NumberFormat('#,##0.####', 'id_ID').format(value);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const tealColor = Color(0xFF008080);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Obx(() {
        final currencies = controller.availableCurrencies;
        final result = controller.convertedAmount;
        final unitRate = controller.unitRate;

        if (currencies.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.only(top: 120),
              child: Text(
                'Data kurs belum tersedia. Tarik ke bawah pada tab Kurs untuk memuat data.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final fromValue = currencies.contains(controller.fromCurrency.value)
            ? controller.fromCurrency.value
            : currencies.first;
        final toValue = currencies.contains(controller.toCurrency.value)
            ? controller.toCurrency.value
            : currencies.last;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 0,
              color: colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dari',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    _buildCurrencyDropdown(
                      context: context,
                      value: fromValue,
                      currencies: currencies,
                      onChanged: controller.setFromCurrency,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: controller.amountController,
                      onChanged: controller.onAmountChanged,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      decoration: InputDecoration(
                        hintText: '0',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme.outlineVariant,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: tealColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Divider(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.6,
                          ),
                        ),
                        Material(
                          color: tealColor,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: IconButton(
                            onPressed: controller.swapCurrencies,
                            icon: const Icon(
                              Icons.swap_vert,
                              color: Colors.white,
                            ),
                            tooltip: 'Tukar Mata Uang',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ke',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    _buildCurrencyDropdown(
                      context: context,
                      value: toValue,
                      currencies: currencies,
                      onChanged: controller.setToCurrency,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: Theme.of(context).brightness == Brightness.dark
                      ? [
                          colorScheme.primaryContainer,
                          colorScheme.primaryContainer.withValues(alpha: 0.7),
                        ]
                      : [
                          const Color(0xFFE0F2F1),
                          const Color(0xFFB2DFDB),
                        ],
                ),
                border: Border.all(
                  color: tealColor.withValues(alpha: 0.25),
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hasil Konversi',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    result != null ? _formatResult(result, toValue) : '-',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 8),
                  if (unitRate != null)
                    Text(
                      '1 $fromValue = ${_formatUnitRate(unitRate)} $toValue',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onPrimaryContainer
                                .withValues(alpha: 0.8),
                          ),
                    ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildCurrencyDropdown({
    required BuildContext context,
    required String value,
    required List<String> currencies,
    required ValueChanged<String> onChanged,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down),
          items: currencies.map((code) {
            final name = CurrencyHelper.getName(
              code,
              {code: controller.getCurrencyName(code)},
            );
            return DropdownMenuItem<String>(
              value: code,
              child: Row(
                children: [
                  CurrencyHelper.buildFlagAvatar(context, code, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '$code - $name',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              onChanged(val);
            }
          },
        ),
      ),
    );
  }
}
