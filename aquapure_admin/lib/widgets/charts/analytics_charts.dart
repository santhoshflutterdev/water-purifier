import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/utils/admin_formatters.dart';

class RevenueBarChart extends StatelessWidget {
  final List<OrderModel> orders;

  const RevenueBarChart({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dailyTotals = List<double>.filled(7, 0);
    for (final order in orders) {
      if (order.status == OrderStatus.cancelled) continue;
      final diff = now.difference(order.createdAt).inDays;
      if (diff >= 0 && diff < 7) {
        dailyTotals[6 - diff] += order.totalAmount;
      }
    }

    final maxY = dailyTotals.reduce((a, b) => a > b ? a : b);
    final effectiveMax = maxY <= 0 ? 10000.0 : maxY * 1.25;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '7-Day Revenue Trend',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 230,
              child: BarChart(
                BarChartData(
                  maxY: effectiveMax,
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, _) {
                          final day = now.subtract(Duration(days: 6 - val.toInt()));
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text('${day.day}/${day.month}',
                                style: const TextStyle(fontSize: 11)),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(7, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: dailyTotals[i],
                          width: 22,
                          borderRadius: BorderRadius.circular(6),
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrderStatusPieChart extends StatelessWidget {
  final List<OrderModel> orders;

  const OrderStatusPieChart({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final o in orders) {
      counts[o.status] = (counts[o.status] ?? 0) + 1;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Status Distribution',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 230,
              child: counts.isEmpty
                  ? const Center(child: Text('No orders yet'))
                  : Row(
                      children: [
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              centerSpaceRadius: 42,
                              sectionsSpace: 3,
                              sections: counts.entries.map((e) {
                                return PieChartSectionData(
                                  value: e.value.toDouble(),
                                  title: '${e.value}',
                                  color: AdminFormatters.orderColor(e.key),
                                  radius: 52,
                                  titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: counts.entries.map((e) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: AdminFormatters.orderColor(e.key),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${OrderStatus.label(e.key)} (${e.value})',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
