import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/kurs_service.dart';
import '../services/storage_service.dart';

class KursController extends GetxController {
  final KursService _kursService = Get.find<KursService>();
  final StorageService _storage = Get.find<StorageService>();

  late final TextEditingController searchController;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isOfflineCache = false.obs;

  final RxString baseCurrency = 'USD'.obs;
  final RxString lastUpdatedDate = ''.obs;
  final Rxn<DateTime> lastFetchedTime = Rxn<DateTime>();

  final RxMap<String, double> rates = <String, double>{}.obs;
  final RxMap<String, String> currencies = <String, String>{}.obs;
  final RxList<String> favorites = <String>[].obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    baseCurrency.value = _storage.baseCurrency;
    favorites.assignAll(_storage.getFavorites());

    _loadInitialCache();
    fetchData();
  }

  void _loadInitialCache() {
    final cachedCurrencies = _storage.getCurrenciesCache();
    if (cachedCurrencies.isNotEmpty) {
      currencies.assignAll(cachedCurrencies);
    }

    final cachedRates = _storage.getRatesCache(baseCurrency.value);
    if (cachedRates != null) {
      rates.assignAll(cachedRates.rates);
      lastUpdatedDate.value = cachedRates.date;
      lastFetchedTime.value = _storage.getRatesCacheTime(baseCurrency.value);
    }
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      if (currencies.isEmpty) {
        final fetchedCurrencies = await _kursService.fetchCurrencies();
        currencies.assignAll(fetchedCurrencies);
        await _storage.saveCurrenciesCache(fetchedCurrencies);
      }

      final fetchedRates = await _kursService.fetchLatestRates(
        baseCurrency.value,
      );
      rates.assignAll(fetchedRates.rates);
      lastUpdatedDate.value = fetchedRates.date;
      lastFetchedTime.value = DateTime.now();
      isOfflineCache.value = false;

      await _storage.saveRatesCache(fetchedRates);
    } catch (e) {
      final cachedRates = _storage.getRatesCache(baseCurrency.value);
      final cachedCurrencies = _storage.getCurrenciesCache();

      if (cachedCurrencies.isNotEmpty && currencies.isEmpty) {
        currencies.assignAll(cachedCurrencies);
      }

      if (cachedRates != null && cachedRates.rates.isNotEmpty) {
        rates.assignAll(cachedRates.rates);
        lastUpdatedDate.value = cachedRates.date;
        lastFetchedTime.value = _storage.getRatesCacheTime(baseCurrency.value);
        isOfflineCache.value = true;
      } else {
        errorMessage.value =
            'Gagal memuat data kurs. Periksa koneksi internet Anda dan coba lagi.';
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeBaseCurrency(String newBase) async {
    if (newBase == baseCurrency.value) return;
    baseCurrency.value = newBase;
    await _storage.setBaseCurrency(newBase);
    await fetchData();
  }

  Future<void> toggleFavorite(String code) async {
    if (favorites.contains(code)) {
      favorites.remove(code);
    } else {
      favorites.add(code);
    }
    await _storage.saveFavorites(favorites.toList());
  }

  bool isFavorite(String code) => favorites.contains(code);

  void updateSearchQuery(String query) {
    searchQuery.value = query.trim().toLowerCase();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  List<String> get baseCurrencyOptions {
    final codes = <String>{...currencies.keys, ...rates.keys, baseCurrency.value};
    final sorted = codes.toList()..sort();
    return sorted;
  }

  List<String> get filteredCodes {
    final query = searchQuery.value;
    final allCodes = rates.keys.toList()..sort();

    if (query.isEmpty) {
      return allCodes;
    }

    return allCodes.where((code) {
      final name = (currencies[code] ?? '').toLowerCase();
      return code.toLowerCase().contains(query) || name.contains(query);
    }).toList();
  }

  List<String> get favoriteCodes {
    final favSet = favorites.toSet();
    return filteredCodes.where((code) => favSet.contains(code)).toList();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
