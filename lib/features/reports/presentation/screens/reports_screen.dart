import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/utils/formatters.dart';
import 'package:zayyak/features/reports/domain/entities/sales_report.dart';
import 'package:zayyak/features/reports/presentation/providers/reports_providers.dart';
import 'package:zayyak/features/reports/presentation/widgets/sales_bar_chart.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final report = ref.watch(salesReportProvider(_days));

    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير'),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(salesReportProvider),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 7, label: Text('آخر 7 أيام')),
                  ButtonSegment(value: 30, label: Text('آخر 30 يوماً')),
                ],
                selected: {_days},
                onSelectionChanged: (selection) =>
                    setState(() => _days = selection.first),
              ),
              const SizedBox(height: 16),
              report.when(
                loading: () => const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Padding(
                  padding: const EdgeInsets.only(top: 48),
                  child: Column(
                    children: [
                      Text(error.toString(), textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => ref.invalidate(salesReportProvider),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
                data: (data) => _ReportBody(report: data, days: _days),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  const _ReportBody({required this.report, required this.days});

  final SalesReport report;
  final int days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final series = report.lastDays(DateTime.now(), days);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _Kpi(
              title: 'المبيعات',
              value: formatMoney(report.totalRevenue),
              icon: Icons.payments_outlined,
            ),
            _Kpi(
              title: 'الطلبات',
              value: formatCount(report.totalOrders),
              icon: Icons.receipt_long_outlined,
            ),
            _Kpi(
              title: 'عمولة المنصة',
              value: formatMoney(report.totalCommission),
              icon: Icons.percent,
            ),
            _Kpi(
              title: 'صافي ما يبقى لك',
              value: formatMoney(report.netRevenue),
              icon: Icons.account_balance_wallet_outlined,
              highlight: true,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'المبيعات تشمل رسوم الشحن، ولا تشمل الطلبات الملغية.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        Text('المبيعات اليومية', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SalesBarChart(days: series),
          ),
        ),
        const SizedBox(height: 24),
        Text('الأكثر مبيعاً', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (report.topProducts.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('لا توجد مبيعات بعد'),
          )
        else
          Card(
            child: Column(
              children: [
                for (var i = 0; i < report.topProducts.length; i++)
                  ListTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text(report.topProducts[i].name),
                    subtitle: Text(
                      '${formatCount(report.topProducts[i].unitsSold)} قطعة',
                    ),
                    trailing: Text(formatMoney(report.topProducts[i].revenue)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.title,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  final String title;
  final String value;
  final IconData icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 190,
      child: Card(
        color: highlight ? scheme.primaryContainer : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
