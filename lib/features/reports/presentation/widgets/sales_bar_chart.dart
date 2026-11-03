import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/reports/domain/entities/daily_sales.dart';

/// Minimal bar chart: one bar per day, height relative to the best day.
class SalesBarChart extends StatelessWidget {
  const SalesBarChart({required this.days, super.key});

  final List<DailySales> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxValue = days.fold<double>(0, (m, d) => math.max(m, d.revenue));

    return Column(
      children: [
        SizedBox(
          height: 160,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final d in days)
                Expanded(
                  child: Tooltip(
                    message:
                        '${formatShortDate(d.day)}\n${formatMoney(d.revenue)}'
                        '\n${d.ordersCount} طلب',
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: maxValue == 0
                            ? 0.02
                            : math.max(0.02, d.revenue / maxValue),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            color: d.revenue == 0
                                ? theme.colorScheme.surfaceContainerHighest
                                : theme.colorScheme.primary,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        if (days.isNotEmpty)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatShortDate(days.first.day),
                style: theme.textTheme.bodySmall,
              ),
              Text(
                formatShortDate(days.last.day),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
      ],
    );
  }
}
