import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../data/constants.dart';

/// Stat card with trend indicator (arrow up/down + percentage)
class TrendStatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;
  final double? trendPercent; // positive = up, negative = down, null = no trend

  const TrendStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.trendPercent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              if (trendPercent != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (trendPercent! >= 0 ? kSuccess : kDanger).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        trendPercent! >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                        size: 14,
                        color: trendPercent! >= 0 ? kSuccess : kDanger,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${trendPercent! >= 0 ? '+' : ''}${trendPercent!.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: trendPercent! >= 0 ? kSuccess : kDanger,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('$value', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: kTextSub)),
        ],
      ),
    );
  }
}

/// Bar chart showing complaints by month
class MonthlyBarChart extends StatelessWidget {
  final Map<String, int> data; // month label -> count
  final Color barColor;

  const MonthlyBarChart({
    super.key,
    required this.data,
    this.barColor = kPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    final maxVal = entries.isEmpty ? 1 : entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(kPad),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Oylik murojaatlar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 4),
          const Text('Oxirgi 6 oy statistikasi', style: TextStyle(fontSize: 12, color: kTextSub)),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (maxVal * 1.2).toDouble(),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => kText,
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${entries[group.x.toInt()].key}\n${rod.toY.toInt()} ta',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        final i = val.toInt();
                        if (i < 0 || i >= entries.length) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(entries[i].key, style: const TextStyle(fontSize: 11, color: kTextSub, fontWeight: FontWeight.w500)),
                        );
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (val, meta) {
                        if (val == 0) return const SizedBox.shrink();
                        return Text('${val.toInt()}', style: const TextStyle(fontSize: 10, color: kTextSub));
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: (maxVal / 4).clamp(1, 100).toDouble(),
                  getDrawingHorizontalLine: (val) => FlLine(color: kBorder, strokeWidth: 1),
                ),
                barGroups: entries.asMap().entries.map((e) {
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value.value.toDouble(),
                        color: barColor,
                        width: 24,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: (maxVal * 1.2).toDouble(),
                          color: barColor.withValues(alpha: 0.06),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
              duration: const Duration(milliseconds: 400),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pie/Donut chart showing complaints by category
class CategoryPieChart extends StatelessWidget {
  final Map<String, int> data; // category id -> count
  final String title;

  const CategoryPieChart({
    super.key,
    required this.data,
    this.title = 'Kategoriya bo\'yicha',
  });

  @override
  Widget build(BuildContext context) {
    final total = data.values.fold(0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();

    final sorted = data.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(kPad),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 140, height: 140,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 36,
                    sections: sorted.map((e) {
                      final cat = getCategoryById(e.key);
                      final pct = (e.value / total * 100);
                      return PieChartSectionData(
                        value: e.value.toDouble(),
                        color: cat?.color ?? kTextSub,
                        radius: 28,
                        title: '${pct.round()}%',
                        titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                        titlePositionPercentageOffset: 0.55,
                      );
                    }).toList(),
                  ),
                  duration: const Duration(milliseconds: 400),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: sorted.take(6).map((e) {
                    final cat = getCategoryById(e.key);
                    final pct = (e.value / total * 100).round();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 10, height: 10,
                            decoration: BoxDecoration(
                              color: cat?.color ?? kTextSub,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              cat?.uz ?? e.key,
                              style: const TextStyle(fontSize: 12, color: kText),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text('$pct%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cat?.color ?? kTextSub)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Status distribution horizontal bar chart
class StatusDistribution extends StatelessWidget {
  final Map<String, int> statusCounts;

  const StatusDistribution({super.key, required this.statusCounts});

  @override
  Widget build(BuildContext context) {
    final total = statusCounts.values.fold(0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(kPad),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Status taqsimoti', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 16),
          // Stacked progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 12,
              child: Row(
                children: statusCounts.entries.where((e) => e.value > 0).map((e) {
                  final s = getStatusById(e.key);
                  return Expanded(
                    flex: e.value,
                    child: Container(color: s?.color ?? kTextSub),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...statusCounts.entries.where((e) => e.value > 0).map((e) {
            final s = getStatusById(e.key);
            final pct = (e.value / total * 100).round();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 10, height: 10,
                    decoration: BoxDecoration(color: s?.color ?? kTextSub, borderRadius: BorderRadius.circular(3)),
                  ),
                  const SizedBox(width: 8),
                  Icon(s?.icon ?? Icons.circle, size: 14, color: s?.color ?? kTextSub),
                  const SizedBox(width: 4),
                  Text(s?.label ?? e.key, style: const TextStyle(fontSize: 13, color: kText)),
                  const Spacer(),
                  Text('${e.value}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: s?.color ?? kTextSub)),
                  const SizedBox(width: 6),
                  Text('($pct%)', style: const TextStyle(fontSize: 11, color: kTextSub)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Worker workload chart
class WorkerLoadChart extends StatelessWidget {
  final Map<String, int> workerCounts; // worker id -> assigned count

  const WorkerLoadChart({super.key, required this.workerCounts});

  @override
  Widget build(BuildContext context) {
    final entries = workerCounts.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.isEmpty) return const SizedBox.shrink();

    final maxVal = entries.first.value;

    return Container(
      padding: const EdgeInsets.all(kPad),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Xodimlar yuklamasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
          const SizedBox(height: 4),
          const Text('Tayinlangan murojaatlar soni', style: TextStyle(fontSize: 12, color: kTextSub)),
          const SizedBox(height: 16),
          ...entries.map((e) {
            final w = getWorkerById(e.key);
            final pct = e.value / maxVal;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 100,
                    child: Row(
                      children: [
                        Text(w?.emoji ?? '', style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            w?.uz ?? e.key,
                            style: const TextStyle(fontSize: 12, color: kText, fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: kPrimary.withValues(alpha: 0.08),
                        color: kPrimary,
                        minHeight: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${e.value}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kPrimary)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Resolution time card
class AvgResolutionCard extends StatelessWidget {
  final double avgDays;
  final double? prevAvgDays;

  const AvgResolutionCard({super.key, required this.avgDays, this.prevAvgDays});

  @override
  Widget build(BuildContext context) {
    double? trend;
    if (prevAvgDays != null && prevAvgDays! > 0) {
      trend = ((avgDays - prevAvgDays!) / prevAvgDays! * 100);
    }
    // For resolution time, negative trend (faster) is good
    final isGood = trend != null && trend <= 0;

    return TrendStatCard(
      label: "O'rtacha hal etish (kun)",
      value: avgDays.round(),
      color: const Color(0xFF0984E3),
      icon: Icons.timer_rounded,
      trendPercent: trend != null ? (isGood ? trend : trend) : null,
    );
  }
}
