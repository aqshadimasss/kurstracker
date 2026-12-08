import 'package:flutter/material.dart';

class CurrencyHelper {
  static const Map<String, String> _flags = {
    'AUD': '🇦🇺',
    'BGN': '🇧🇬',
    'BRL': '🇧🇷',
    'CAD': '🇨🇦',
    'CHF': '🇨🇭',
    'CNY': '🇨🇳',
    'CZK': '🇨🇿',
    'DKK': '🇩🇰',
    'EUR': '🇪🇺',
    'GBP': '🇬🇧',
    'HKD': '🇭🇰',
    'HUF': '🇭🇺',
    'IDR': '🇮🇩',
    'ILS': '🇮🇱',
    'INR': '🇮🇳',
    'ISK': '🇮🇸',
    'JPY': '🇯🇵',
    'KRW': '🇰🇷',
    'MXN': '🇲🇽',
    'MYR': '🇲🇾',
    'NOK': '🇳🇴',
    'NZD': '🇳🇿',
    'PHP': '🇵🇭',
    'PLN': '🇵🇱',
    'RON': '🇷🇴',
    'SEK': '🇸🇪',
    'SGD': '🇸🇬',
    'THB': '🇹🇭',
    'TRY': '🇹🇷',
    'USD': '🇺🇸',
    'ZAR': '🇿🇦',
  };

  static const Map<String, String> _indonesianNames = {
    'AUD': 'Dolar Australia',
    'BGN': 'Lev Bulgaria',
    'BRL': 'Real Brasil',
    'CAD': 'Dolar Kanada',
    'CHF': 'Franc Swiss',
    'CNY': 'Yuan Tiongkok',
    'CZK': 'Koruna Ceko',
    'DKK': 'Krone Denmark',
    'EUR': 'Euro',
    'GBP': 'Pound Inggris',
    'HKD': 'Dolar Hong Kong',
    'HUF': 'Forint Hungaria',
    'IDR': 'Rupiah Indonesia',
    'ILS': 'Shekel Israel',
    'INR': 'Rupee India',
    'ISK': 'Krona Islandia',
    'JPY': 'Yen Jepang',
    'KRW': 'Won Korea Selatan',
    'MXN': 'Peso Meksiko',
    'MYR': 'Ringgit Malaysia',
    'NOK': 'Krone Norwegia',
    'NZD': 'Dolar Selandia Baru',
    'PHP': 'Peso Filipina',
    'PLN': 'Zloty Polandia',
    'RON': 'Leu Rumania',
    'SEK': 'Krona Swedia',
    'SGD': 'Dolar Singapura',
    'THB': 'Baht Thailand',
    'TRY': 'Lira Turki',
    'USD': 'Dolar AS',
    'ZAR': 'Rand Afrika Selatan',
  };

  static const Map<String, String> _symbols = {
    'IDR': 'Rp',
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'JPY': '¥',
    'CNY': '¥',
    'SGD': 'S\$',
    'AUD': 'A\$',
    'MYR': 'RM',
    'THB': '฿',
    'KRW': '₩',
    'INR': '₹',
    'PHP': '₱',
  };

  static String getFlag(String code) => _flags[code] ?? '';

  static String getName(String code, Map<String, String> apiCurrencies) {
    return _indonesianNames[code] ?? apiCurrencies[code] ?? code;
  }

  static String? getSymbol(String code) => _symbols[code];

  static Widget buildFlagAvatar(
    BuildContext context,
    String code, {
    double size = 40,
  }) {
    final flag = getFlag(code);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: flag.isNotEmpty
          ? Text(
              flag,
              style: TextStyle(fontSize: size * 0.56),
            )
          : Text(
              code.length >= 2 ? code.substring(0, 2) : code,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: size * 0.34,
                color: colorScheme.primary,
              ),
            ),
    );
  }
}
