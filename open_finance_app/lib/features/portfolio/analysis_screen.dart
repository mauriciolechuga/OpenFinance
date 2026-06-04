import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:open_finance_app/models/net_worth_history.dart';
import 'package:open_finance_app/services/portfolio_service.dart';
import 'package:open_finance_app/theme/colors.dart';
import 'package:open_finance_app/utils/formatters.dart';

/// Net-worth-over-time chart from `GET /portfolio/networth/history`.
///
/// A range selector (30D / 90D / All) re-queries the backend with `?days=N`;
/// the header shows the latest value and the change across the selected range.
class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

/// A selectable time window. `days == null` means the full history.
class _Range {
  final String label;
  final int? days;
  const _Range(this.label, this.days);
}

const _ranges = [
  _Range('30D', 30),
  _Range('90D', 90),
  _Range('All', null),
];

class _AnalysisScreenState extends State<AnalysisScreen> {
  final _portfolio = PortfolioService();
  _Range _range = _ranges.first;
  late Future<NetWorthHistory> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<NetWorthHistory> _load() =>
      _portfolio.fetchNetWorthHistory(days: _range.days);

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  void _selectRange(_Range range) {
    if (range == _range) return;
    setState(() {
      _range = range;
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: const Text('Trends',
            style: TextStyle(color: AppColors.textSecondary)),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<NetWorthHistory>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _Scrollable(
                child: _Message(
                  icon: Icons.error_outline,
                  color: AppColors.accentRed,
                  text: snapshot.error.toString(),
                ),
              );
            }
            final history = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _RangeSelector(selected: _range, onSelect: _selectRange),
                const SizedBox(height: 16),
                if (history.points.isEmpty)
                  const _Message(
                    icon: Icons.show_chart,
                    color: AppColors.dividerColor,
                    text:
                        'No net-worth history yet. Link an account and check back '
                        'after a sync.',
                  )
                else
                  _HistoryView(history: history),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RangeSelector extends StatelessWidget {
  final _Range selected;
  final ValueChanged<_Range> onSelect;
  const _RangeSelector({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _ranges.map((range) {
        final isSelected = range == selected;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ChoiceChip(
            label: Text(range.label),
            selected: isSelected,
            onSelected: (_) => onSelect(range),
            selectedColor: AppColors.primaryColor,
            labelStyle: TextStyle(
              color: isSelected
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _HistoryView extends StatelessWidget {
  final NetWorthHistory history;
  const _HistoryView({required this.history});

  @override
  Widget build(BuildContext context) {
    final points = history.points;
    final first = points.first.netWorth;
    final last = points.last.netWorth;
    final change = last - first;
    final pct = first == 0 ? null : change / first * 100;
    final up = change >= 0;
    final changeColor = up ? AppColors.accentGreen : AppColors.accentRed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Current net worth',
            style:
                TextStyle(color: AppColors.textPrimary.withValues(alpha: 0.7))),
        const SizedBox(height: 4),
        Text(
          formatMoney(last, history.currency),
          style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor),
        ),
        const SizedBox(height: 4),
        if (points.length > 1)
          Row(
            children: [
              Icon(up ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 16, color: changeColor),
              const SizedBox(width: 4),
              Text(
                '${formatMoney(change.abs(), history.currency)}'
                '${pct == null ? '' : ' (${pct.abs().toStringAsFixed(1)}%)'}',
                style: TextStyle(color: changeColor, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 6),
              Text('over this range',
                  style: TextStyle(
                      color: AppColors.textPrimary.withValues(alpha: 0.6))),
            ],
          ),
        const SizedBox(height: 24),
        SizedBox(height: 240, child: _NetWorthChart(points: points)),
        const SizedBox(height: 8),
        Center(
          child: Text(
            '${formatDate(points.first.date)} – ${formatDate(points.last.date)}',
            style: TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary.withValues(alpha: 0.6)),
          ),
        ),
      ],
    );
  }
}

class _NetWorthChart extends StatelessWidget {
  final List<NetWorthPoint> points;
  const _NetWorthChart({required this.points});

  @override
  Widget build(BuildContext context) {
    // X axis is the point index (evenly spaced); a single point can't draw a
    // line, so render it as a dot instead.
    final spots = [
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].netWorth),
    ];

    final values = points.map((p) => p.netWorth);
    final minY = values.reduce((a, b) => a < b ? a : b);
    final maxY = values.reduce((a, b) => a > b ? a : b);
    // Pad the vertical range so the line isn't flush against the edges.
    final pad = (maxY - minY) == 0 ? (maxY == 0 ? 1 : maxY * 0.1) : (maxY - minY) * 0.1;

    return LineChart(
      LineChartData(
        minY: minY - pad,
        maxY: maxY + pad,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
              color: AppColors.dividerColor.withValues(alpha: 0.2),
              strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              getTitlesWidget: (value, meta) {
                if (value == meta.min || value == meta.max) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(_compact(value),
                      style: const TextStyle(fontSize: 10)),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touched) => touched.map((spot) {
              final point = points[spot.x.toInt()];
              return LineTooltipItem(
                '${formatMoney(point.netWorth, point.currency)}\n'
                '${formatDate(point.date)}',
                const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppColors.primaryColor,
            barWidth: 3,
            dotData: FlDotData(show: points.length == 1),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primaryColor.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }

  /// Compact money label for the Y axis, e.g. `$26.3k`, `$1.2M`.
  static String _compact(double value) {
    final abs = value.abs();
    if (abs >= 1000000) return '\$${(value / 1000000).toStringAsFixed(1)}M';
    if (abs >= 1000) return '\$${(value / 1000).toStringAsFixed(1)}k';
    return '\$${value.toStringAsFixed(0)}';
  }
}

class _Scrollable extends StatelessWidget {
  final Widget child;
  const _Scrollable({required this.child});

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Center(child: child),
      ),
    ]);
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const _Message(
      {required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
