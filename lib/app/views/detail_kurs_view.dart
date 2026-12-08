import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/detail_kurs_controller.dart';

class DetailKursView extends GetView<DetailKursController> {
  const DetailKursView({super.key});

  String _formatRate(double rate) {
    if (rate >= 100) {
      return NumberFormat('#,##0.00', 'id_ID').format(rate);
    }
    return NumberFormat('#,##0.0000', 'id_ID').format(rate);
  }

  @override
  Widget build(BuildContext context) {
    final args = controller.args;
    final colorScheme = Theme.of(context).colorScheme;
    const tealColor = Color(0xFF008080);

    return Scaffold(
      appBar: AppBar(
        title: Text('${args.baseCode} → ${args.targetCode}'),
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                controller.isFavorite ? Icons.star : Icons.star_border,
                color: controller.isFavorite ? Colors.amber : null,
              ),
              tooltip: controller.isFavorite
                  ? 'Hapus dari Favorit'
                  : 'Tambah ke Favorit',
              onPressed: controller.toggleFavorite,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 0,
              color: colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${args.targetCode} — ${args.targetName}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '1 ${args.baseCode} = ${_formatRate(args.currentRate)} ${args.targetCode}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                    ),
                    if (args.date.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Tanggal kurs: ${args.date}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => Row(
                children: [
                  ChoiceChip(
                    label: const Text('7 Hari'),
                    selected: controller.selectedDays.value == 7,
                    onSelected: (_) => controller.fetchHistory(7),
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text('30 Hari'),
                    selected: controller.selectedDays.value == 30,
                    onSelected: (_) => controller.fetchHistory(30),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 20, 18, 12),
                child: SizedBox(
                  height: 240,
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (controller.errorMessage.value.isNotEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              controller.errorMessage.value,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () => controller.fetchHistory(
                                controller.selectedDays.value,
                              ),
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      );
                    }

                    final points = controller.historyPoints;
                    if (points.isEmpty) {
                      return const Center(
                        child: Text('Data historis tidak tersedia.'),
                      );
                    }

                    final spots = List.generate(
                      points.length,
                      (index) => FlSpot(index.toDouble(), points[index].rate),
                    );

                    final minVal = controller.minRate ?? 0;
                    final maxVal = controller.maxRate ?? 0;
                    final padding = (maxVal - minVal) == 0
                        ? (maxVal * 0.01 == 0 ? 1.0 : maxVal * 0.01)
                        : (maxVal - minVal) * 0.15;

                    return LineChart(
                      LineChartData(
                        minY: minVal - padding,
                        maxY: maxVal + padding,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: colorScheme.outlineVariant.withValues(
                              alpha: 0.4,
                            ),
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 56,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value >= 100
                                      ? NumberFormat.compact().format(value)
                                      : value.toStringAsFixed(2),
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: (points.length / 4)
                                  .ceilToDouble()
                                  .clamp(1, 30),
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 || idx >= points.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    DateFormat('dd/MM')
                                        .format(points[idx].date),
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipItems: (touchedSpots) {
                              return touchedSpots.map((spot) {
                                final idx = spot.x.toInt();
                                final dateStr = idx >= 0 && idx < points.length
                                    ? DateFormat('dd MMM')
                                        .format(points[idx].date)
                                    : '';
                                return LineTooltipItem(
                                  '$dateStr\n${_formatRate(spot.y)}',
                                  const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                );
                              }).toList();
                            },
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: tealColor,
                            barWidth: 3,
                            dotData: FlDotData(show: points.length <= 10),
                            belowBarData: BarAreaData(
                              show: true,
                              color: tealColor.withValues(alpha: 0.15),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(() {
              final maxVal = controller.maxRate;
              final minVal = controller.minRate;
              return Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Tertinggi',
                      value: maxVal != null ? _formatRate(maxVal) : '-',
                      icon: Icons.trending_up,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Terendah',
                      value: minVal != null ? _formatRate(minVal) : '-',
                      icon: Icons.trending_down,
                      color: Colors.red,
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
