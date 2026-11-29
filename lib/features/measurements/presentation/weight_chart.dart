import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../domain/measurement_series.dart';

/// Kilo ölçümlerini tarih sırasıyla gösteren grafik.
class WeightChart extends StatelessWidget {
  const WeightChart({super.key, required this.points});

  final List<WeightPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const EmptyState(message: 'Grafik için kilo ölçümü ekle.');
    }

    final isSinglePoint = points.length == 1;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kilo grafiği'),
          const SizedBox(height: 16),
          SizedBox(height: 190, child: LineChart(_chartData(context))),
          if (isSinglePoint) ...[
            const SizedBox(height: 12),
            const Text('Grafik için en az iki ölçüm gerekli.'),
          ],
        ],
      ),
    );
  }

  LineChartData _chartData(BuildContext context) {
    final first = points.first;
    final last = points.last;
    final maxX = last.at.difference(first.at).inMinutes.toDouble();
    final values = points.map((point) => point.kg).toList();
    final minValue = values.reduce(min);
    final maxValue = values.reduce(max);
    final padding = maxValue == minValue ? 1.0 : (maxValue - minValue) * 0.15;
    final textStyle =
        Theme.of(context).textTheme.labelSmall ?? const TextStyle();

    return LineChartData(
      minX: 0,
      maxX: maxX == 0 ? 1 : maxX,
      minY: max(0, minValue - padding),
      maxY: maxValue + padding,
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) =>
              Theme.of(context).colorScheme.secondaryContainer,
          tooltipBorderRadius: BorderRadius.circular(14),
          tooltipPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          getTooltipItems: (spots) => spots.map((spot) {
            final point = points[spot.spotIndex];
            return LineTooltipItem(
              '${NumberFormat.decimalPattern('tr_TR').format(point.kg)} kg\n'
              '${DateFormat('d MMM HH:mm', 'tr_TR').format(point.at)}',
              Theme.of(context).textTheme.bodyMedium ?? textStyle,
            );
          }).toList(),
        ),
      ),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 42,
            getTitlesWidget: (value, _) => Text(
              NumberFormat.decimalPattern('tr_TR').format(value),
              style: textStyle,
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: points.length > 1,
            reservedSize: 28,
            interval: maxX == 0 ? 1 : maxX,
            getTitlesWidget: (value, _) {
              if (value == 0) {
                return Text(
                  DateFormat('d MMM', 'tr_TR').format(first.at),
                  style: textStyle,
                );
              }

              return Text(
                DateFormat('d MMM', 'tr_TR').format(last.at),
                style: textStyle,
              );
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: [
            for (final point in points)
              FlSpot(
                point.at.difference(first.at).inMinutes.toDouble(),
                point.kg,
              ),
          ],
          isCurved: points.length > 2,
          barWidth: 3,
          color: Theme.of(context).colorScheme.primary,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(show: false),
        ),
      ],
    );
  }
}
