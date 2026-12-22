import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/titan_theme.dart';
import 'analytics_bloc.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AnalyticsBloc(),
      child: const _AnalyticsView(),
    );
  }
}

class _AnalyticsView extends StatelessWidget {
  const _AnalyticsView();

  void _showLockerFeedback(BuildContext context, AnalyticsState state) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            state.isLockerUnlocked
                ? 'LOCKER #${state.lockerNumber} UNLOCKED'
                : 'LOCKER #${state.lockerNumber} SECURED',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: TitanClubTheme.gold,
                ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TitanClubTheme.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _TopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Analytics',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 24),
                    BlocBuilder<AnalyticsBloc, AnalyticsState>(
                      builder: (context, state) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _MembershipTierCard(state: state),
                          const SizedBox(height: 16),
                          _CurrentSessionCard(
                            state: state,
                            onUnlockToggle: () {
                              context.read<AnalyticsBloc>().toggleLocker();
                              _showLockerFeedback(
                                context,
                                context.read<AnalyticsBloc>().state,
                              );
                            },
                            onOpenSession: () => context.push('/session'),
                          ),
                          const SizedBox(height: 16),
                          _PerformanceMetricsCard(state: state),
                          const SizedBox(height: 16),
                          _GuestPrivilegesCard(state: state),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    const _RecentActivityCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: TitanClubTheme.cardStroke),
              color: TitanClubTheme.card,
            ),
            alignment: Alignment.center,
            child: Text(
              'T',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: TitanClubTheme.gold,
                    fontSize: 15,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              'TITAN CLUB',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: TitanClubTheme.gold,
                    letterSpacing: 4,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined, size: 26),
            color: TitanClubTheme.gold,
          ),
        ],
      ),
    );
  }
}

TextStyle? _sectionLabel(BuildContext context) =>
    Theme.of(context).textTheme.labelLarge?.copyWith(
          letterSpacing: 1.6,
          fontSize: 11,
        );

class _MembershipTierCard extends StatelessWidget {
  const _MembershipTierCard({required this.state});

  final AnalyticsState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.fromRGBO(197, 160, 89, 0.06), Colors.transparent],
        ),
        color: TitanClubTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TitanClubTheme.cardStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MEMBERSHIP TIER', style: _sectionLabel(context)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: TitanClubTheme.goldDeep.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'ELITE STATUS',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(color: TitanClubTheme.gold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            state.membershipTier,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: TitanClubTheme.gold,
                ),
          ),
          const SizedBox(height: 4),
          Text(state.memberSinceLabel,
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.only(top: 14),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: TitanClubTheme.cardStroke),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Next Renewal',
                    style: Theme.of(context).textTheme.bodyMedium),
                Text(
                  state.nextRenewalLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentSessionCard extends StatelessWidget {
  const _CurrentSessionCard({
    required this.state,
    required this.onUnlockToggle,
    required this.onOpenSession,
  });

  final AnalyticsState state;
  final VoidCallback onUnlockToggle;
  final VoidCallback onOpenSession;

  Future<void> _showOptionsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1D2129),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        side: BorderSide(color: TitanClubTheme.cardStroke),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'LOCKER OPTIONS',
                style: _sectionLabel(sheetContext),
              ),
            ),
            for (final option in const ['Extend Rental', 'Report Issue', 'Release Locker'])
              ListTile(
                leading: const Icon(Icons.chevron_right,
                    color: TitanClubTheme.goldDeep),
                title: Text(
                  option,
                  style: Theme.of(sheetContext).textTheme.bodyLarge,
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${option.toUpperCase()} — CONCIERGE NOTIFIED',
                        style:
                            Theme.of(sheetContext).textTheme.labelLarge?.copyWith(
                              color: TitanClubTheme.gold,
                            ),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TitanClubTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TitanClubTheme.cardStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onOpenSession,
            borderRadius: BorderRadius.circular(10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CURRENT SESSION', style: _sectionLabel(context)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.lock,
                              size: 20, color: TitanClubTheme.gold),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.lockerStatusLabel,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: TitanClubTheme.canvas,
                    border: Border.all(color: TitanClubTheme.cardStroke),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.nfc,
                      size: 22, color: TitanClubTheme.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: onUnlockToggle,
                    icon: const Icon(Icons.key, size: 18),
                    label: Text(state.lockerActionLabel),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: () => _showOptionsSheet(context),
                    icon: const Icon(Icons.more_horiz, size: 18),
                    label: const Text('OPTIONS'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color:
                            TitanClubTheme.goldDeep.withValues(alpha: 0.45),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PerformanceMetricsCard extends StatelessWidget {
  const _PerformanceMetricsCard({required this.state});

  final AnalyticsState state;

  @override
  Widget build(BuildContext context) {
    final series = state.compositionSeries;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TitanClubTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TitanClubTheme.cardStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PERFORMANCE METRICS', style: _sectionLabel(context)),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Body Composition',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final range in kMetricRanges) ...[
                _RangeChip(
                  label: range,
                  isSelected: state.selectedRange == range,
                  onTap: () => context
                      .read<AnalyticsBloc>()
                      .selectMetricRange(range),
                ),
                if (range != kMetricRanges.last)
                  const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 24),
          _CompositionChartTile(
            title: 'Body Weight',
            valueLabel: series.weightLabel,
            unitLabel: 'LBS',
            valueColor: TitanClubTheme.textPrimary,
            series: series.bodyWeight,
            labels: series.labels,
          ),
          const SizedBox(height: 28),
          _CompositionChartTile(
            title: 'Lean Mass',
            valueLabel: series.leanMassLabel,
            unitLabel: 'YOY',
            valueColor: TitanClubTheme.gold,
            series: series.leanMass,
            labels: series.labels,
          ),
        ],
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF20242C)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected
                ? TitanClubTheme.goldDeep.withValues(alpha: 0.35)
                : TitanClubTheme.cardStroke,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isSelected
                    ? TitanClubTheme.textPrimary
                    : TitanClubTheme.textSecondary,
              ),
        ),
      ),
    );
  }
}

class _CompositionChartTile extends StatelessWidget {
  const _CompositionChartTile({
    required this.title,
    required this.valueLabel,
    required this.unitLabel,
    required this.valueColor,
    required this.series,
    required this.labels,
  });

  final String title;
  final String valueLabel;
  final String unitLabel;
  final Color valueColor;
  final List<double> series;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  valueLabel,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: valueColor),
                ),
                const SizedBox(width: 4),
                Text(unitLabel, style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 120,
          width: double.infinity,
          child: CustomPaint(
            painter: _CompositionPainter(series: series),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final label in labels)
              Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ],
    );
  }
}

/// Monochromatic off-white curve with a subtle champagne-gold fill under the
/// line and gold data points, per the DESIGN.md graph language.
class _CompositionPainter extends CustomPainter {
  const _CompositionPainter({required this.series});

  final List<double> series;

  static const double _horizontalInset = 6;

  @override
  void paint(Canvas canvas, Size size) {
    if (series.length < 2) return;

    final min = series.reduce((a, b) => a < b ? a : b);
    final max = series.reduce((a, b) => a > b ? a : b);
    final range = (max - min) == 0 ? 1.0 : (max - min);
    final usableWidth = size.width - _horizontalInset * 2;

    Offset pointAt(int index) {
      final x =
          _horizontalInset + index * (usableWidth / (series.length - 1));
      final y =
          size.height - 10 - ((series[index] - min) / range) * (size.height - 20);
      return Offset(x, y);
    }

    final linePath = Path()..moveTo(pointAt(0).dx, pointAt(0).dy);
    for (var i = 1; i < series.length; i++) {
      linePath.lineTo(pointAt(i).dx, pointAt(i).dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(pointAt(series.length - 1).dx, size.height - 2)
      ..lineTo(pointAt(0).dx, size.height - 2)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromRGBO(229, 193, 112, 0.22),
            Color.fromRGBO(229, 193, 112, 0.0),
          ],
        ).createShader(
          Rect.fromLTWH(0, 0, size.width, size.height),
        ),
    );

    // Baseline rule separating chart from axis labels.
    canvas.drawLine(
      Offset(_horizontalInset, size.height - 2),
      Offset(size.width - _horizontalInset, size.height - 2),
      Paint()
        ..color = TitanClubTheme.cardStroke
        ..strokeWidth = 1,
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = TitanClubTheme.textPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final dotPaint = Paint()..color = TitanClubTheme.gold;
    for (var i = 0; i < series.length; i++) {
      canvas.drawCircle(pointAt(i), 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CompositionPainter oldDelegate) =>
      oldDelegate.series != series;
}

class _GuestPrivilegesCard extends StatelessWidget {
  const _GuestPrivilegesCard({required this.state});

  final AnalyticsState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TitanClubTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TitanClubTheme.cardStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('GUEST PRIVILEGES', style: _sectionLabel(context)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${state.guestPassesAvailable}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: TitanClubTheme.gold,
                        ),
                  ),
                  Text(
                    ' / ${state.guestPassesTotal}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          _PrivilegeRow(
            dotColor: TitanClubTheme.gold,
            label: 'Available Passes',
            value: '${state.guestPassesAvailable}',
            emphasized: true,
          ),
          const SizedBox(height: 12),
          _PrivilegeRow(
            dotColor: TitanClubTheme.cardStroke,
            label: 'Used This Month',
            value: '${state.guestPassesUsed}',
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: state.canIssueGuestPass
                  ? () => context.read<AnalyticsBloc>().issueGuestPass()
                  : null,
              icon: const Icon(Icons.person_add_alt, size: 18),
              label: const Text('ISSUE GUEST PASS'),
              style: OutlinedButton.styleFrom(
                disabledForegroundColor:
                    TitanClubTheme.textFaint.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivilegeRow extends StatelessWidget {
  const _PrivilegeRow({
    required this.dotColor,
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final Color dotColor;
  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final textColor = emphasized
        ? TitanClubTheme.textPrimary
        : TitanClubTheme.textSecondary;

    return Container(
      padding: const EdgeInsets.only(bottom: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: TitanClubTheme.cardStroke),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: textColor),
            ),
          ),
          Text(value, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _RecentActivityCard extends StatelessWidget {
  const _RecentActivityCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TitanClubTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TitanClubTheme.cardStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('RECENT ACTIVITY', style: _sectionLabel(context)),
          const SizedBox(height: 20),
          for (final entry in kRecentActivity) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: TitanClubTheme.canvas,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: TitanClubTheme.cardStroke),
                  ),
                  alignment: Alignment.center,
                  child: Icon(entry.icon,
                      size: 16, color: TitanClubTheme.textSecondary),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.title,
                        style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 3),
                    Text(
                      entry.timestampLabel,
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(letterSpacing: 1),
                    ),
                  ],
                ),
              ],
            ),
            if (entry != kRecentActivity.last)
              const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }
}
