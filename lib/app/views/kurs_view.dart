import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/kurs_controller.dart';
import '../models/kurs_model.dart';
import '../routes/app_routes.dart';
import '../utils/currency_helper.dart';

class KursView extends GetView<KursController> {
  const KursView({super.key});

  String _formatRate(double rate) {
    return NumberFormat('#,##0.00', 'id_ID').format(rate);
  }

  String _formatLastUpdated() {
    final apiDate = controller.lastUpdatedDate.value;
    final fetched = controller.lastFetchedTime.value;
    if (fetched != null) {
      final timeStr = DateFormat('HH:mm').format(fetched);
      return 'Diperbarui: Hari ini, $timeStr WIB';
    }
    if (apiDate.isNotEmpty) {
      return 'Diperbarui: $apiDate';
    }
    return 'Diperbarui: -';
  }

  void _openDetail(String code, double rate) {
    Get.toNamed(
      Routes.detailKurs,
      arguments: DetailKursArguments(
        baseCode: controller.baseCurrency.value,
        targetCode: code,
        targetName: CurrencyHelper.getName(code, controller.currencies),
        currentRate: rate,
        date: controller.lastUpdatedDate.value,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const tealColor = Color(0xFF008080);

    return RefreshIndicator(
      onRefresh: controller.fetchData,
      child: Obx(() {
        final isLoading = controller.isLoading.value;
        final error = controller.errorMessage.value;
        final hasRates = controller.rates.isNotEmpty;

        if (isLoading && !hasRates) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 180),
              Center(child: CircularProgressIndicator()),
              SizedBox(height: 16),
              Center(child: Text('Memuat data kurs terbaru...')),
            ],
          );
        }

        if (error.isNotEmpty && !hasRates) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 100),
              Icon(Icons.wifi_off, size: 64, color: colorScheme.error),
              const SizedBox(height: 16),
              Text(
                error,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              Center(
                child: FilledButton.icon(
                  onPressed: controller.fetchData,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ),
            ],
          );
        }

        final favorites = controller.favoriteCodes;
        final allFiltered = controller.filteredCodes;
        final baseCode = controller.baseCurrency.value;
        final baseName = CurrencyHelper.getName(baseCode, controller.currencies);

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (controller.isOfflineCache.value)
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.cloud_off,
                        size: 18,
                        color: colorScheme.onTertiaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Mode Offline: Menampilkan data kurs dari cache lokal.',
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onTertiaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: tealColor,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: tealColor.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Mata Uang Dasar',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (isLoading)
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: baseCode,
                          isExpanded: true,
                          dropdownColor: tealColor,
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white,
                          ),
                          selectedItemBuilder: (context) {
                            return controller.baseCurrencyOptions.map((code) {
                              return Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '1 $baseCode ($baseName)',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList();
                          },
                          items: controller.baseCurrencyOptions.map((code) {
                            final name = CurrencyHelper.getName(
                              code,
                              controller.currencies,
                            );
                            return DropdownMenuItem<String>(
                              value: code,
                              child: Text(
                                '$code — $name',
                                style: const TextStyle(color: Colors.white),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              controller.changeBaseCurrency(val);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatLastUpdated(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: TextField(
                  controller: controller.searchController,
                  onChanged: controller.updateSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari mata uang (misal: IDR, JPY)...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: controller.clearSearch,
                          )
                        : null,
                    filled: true,
                    fillColor: colorScheme.surface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: colorScheme.primary),
                    ),
                  ),
                ),
              ),
            ),
            if (allFiltered.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off, size: 48, color: Colors.grey),
                      SizedBox(height: 8),
                      Text('Mata uang tidak ditemukan'),
                    ],
                  ),
                ),
              )
            else ...[
              if (favorites.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                    child: Text(
                      'Favorit',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final code = favorites[index];
                      final rate = controller.rates[code] ?? 0.0;
                      return _buildCurrencyCard(
                        context: context,
                        code: code,
                        name: CurrencyHelper.getName(
                          code,
                          controller.currencies,
                        ),
                        rate: rate,
                        isFavorite: true,
                      );
                    },
                    childCount: favorites.length,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 14)),
              ],
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                  child: Text(
                    'Semua Mata Uang',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final code = allFiltered[index];
                    final rate = controller.rates[code] ?? 0.0;
                    final isFav = controller.isFavorite(code);
                    return _buildCurrencyCard(
                      context: context,
                      code: code,
                      name: CurrencyHelper.getName(
                        code,
                        controller.currencies,
                      ),
                      rate: rate,
                      isFavorite: isFav,
                    );
                  },
                  childCount: allFiltered.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildCurrencyCard({
    required BuildContext context,
    required String code,
    required String name,
    required double rate,
    required bool isFavorite,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      elevation: 0,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openDetail(code, rate),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              CurrencyHelper.buildFlagAvatar(context, code, size: 42),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      code,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatRate(rate),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  isFavorite ? Icons.star : Icons.star_border,
                  color: isFavorite ? Colors.amber : colorScheme.outline,
                ),
                tooltip:
                    isFavorite ? 'Hapus dari Favorit' : 'Tambah ke Favorit',
                onPressed: () => controller.toggleFavorite(code),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
