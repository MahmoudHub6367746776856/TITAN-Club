import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/titan_theme.dart';
import 'home_bloc.dart';
import 'home_repository.dart';

class DiscoveryHomeScreen extends StatelessWidget {
  const DiscoveryHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(const MockHomeRepository())..loadHome(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final dashboard = state.data;

        if (state.isLoading || dashboard == null) {
          return const Scaffold(
            backgroundColor: TitanClubTheme.canvas,
            body: Center(
              child: CircularProgressIndicator(color: TitanClubTheme.gold),
            ),
          );
        }

        return Scaffold(
          backgroundColor: TitanClubTheme.canvas,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopBar(),
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Welcome Back, ${dashboard.userName}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _MemberAccessCard(
                    tier: dashboard.tier,
                    membershipId: dashboard.membershipId,
                  ),
                  const SizedBox(height: 20),
                  _TodayProtocolCard(dashboard: dashboard),
                  const SizedBox(height: 20),
                  _FacilityStatusCard(
                    busyPercent: dashboard.busyPercent,
                    summary: dashboard.busySummary,
                    detail: dashboard.busyDetail,
                  ),
                  const SizedBox(height: 20),
                  _WeeklyVolumeTrendCard(
                    trend: dashboard.weeklyVolumeTrend,
                    todayLabel: dashboard.todayVolumeLabel,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}

class _GoldCorner extends StatelessWidget {
  const _GoldCorner({required this.alignment});

  final Alignment alignment;

  BorderSide get _side => const BorderSide(color: TitanClubTheme.goldDeep, width: 2);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          border: Border(
            top: alignment.y < 0 ? _side : BorderSide.none,
            bottom: alignment.y > 0 ? _side : BorderSide.none,
            left: alignment.x < 0 ? _side : BorderSide.none,
            right: alignment.x > 0 ? _side : BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _MemberAccessCard extends StatelessWidget {
  const _MemberAccessCard({required this.tier, required this.membershipId});

  final String tier;
  final String membershipId;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
        children: [
          Text(
            'MEMBER ACCESS',
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(letterSpacing: 1.6, fontSize: 11),
          ),
          const SizedBox(height: 18),
          Container(
            width: 176,
            height: 176,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: TitanClubTheme.canvas,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: TitanClubTheme.cardStroke),
            ),
            child: Stack(
              children: [
                Center(
                  child: QrImageView(
                    data: membershipId,
                    version: QrVersions.auto,
                    size: 152,
                    backgroundColor: Colors.transparent,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Color(0xFFE9EBEF),
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Color(0xFFE9EBEF),
                    ),
                  ),
                ),
                const _GoldCorner(alignment: Alignment.topLeft),
                const _GoldCorner(alignment: Alignment.topRight),
                const _GoldCorner(alignment: Alignment.bottomLeft),
                const _GoldCorner(alignment: Alignment.bottomRight),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(tier, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 4),
          Text(
            'ID: $membershipId',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  letterSpacing: 1.4,
                  fontSize: 12,
                ),
          ),
        ],
      ),
    );
  }
}

class _TodayProtocolCard extends StatelessWidget {
  const _TodayProtocolCard({required this.dashboard});

  final HomeDashboardData dashboard;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
            children: [
              Text(
                "TODAY'S PROTOCOL",
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(letterSpacing: 1.6, fontSize: 11),
              ),
              const Icon(Icons.fitness_center,
                  size: 18, color: TitanClubTheme.goldDeep),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            dashboard.workoutTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Est. Duration: ${dashboard.workoutDurationMinutes} min',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          for (final exercise in dashboard.workoutPlan)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: TitanClubTheme.cardStroke),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(exercise.name,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge),
                  ),
                  const SizedBox(width: 12),
                  Text(exercise.sets,
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: () => context.push('/session'),
              style: OutlinedButton.styleFrom(
                foregroundColor: TitanClubTheme.goldDeep,
                side: const BorderSide(color: TitanClubTheme.goldDeep),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('START SESSION'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FacilityStatusCard extends StatelessWidget {
  const _FacilityStatusCard({
    required this.busyPercent,
    required this.summary,
    required this.detail,
  });

  final int busyPercent;
  final String summary;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        color: TitanClubTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TitanClubTheme.cardStroke),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'FACILITY STATUS',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(letterSpacing: 1.6, fontSize: 11),
              ),
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: TitanClubTheme.goldDeep,
                      boxShadow: [
                        BoxShadow(
                          color: Color.fromRGBO(229, 193, 112, 0.6),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'LIVE',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontSize: 11,
                          letterSpacing: 1.6,
                        ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 168,
            height: 168,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: busyPercent / 100,
                  strokeWidth: 6,
                  strokeCap: StrokeCap.round,
                  backgroundColor: TitanClubTheme.cardStroke,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(TitanClubTheme.goldDeep),
                ),
                Center(
                  child: Text.rich(
                    TextSpan(
                      text: '$busyPercent',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 44,
                          ),
                      children: [
                        TextSpan(
                          text: '%',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: TitanClubTheme.textSecondary,
                                    fontSize: 22,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(summary, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _WeeklyVolumeTrendCard extends StatelessWidget {
  const _WeeklyVolumeTrendCard({
    required this.trend,
    required this.todayLabel,
  });

  final List<double> trend;
  final String todayLabel;

  static const double _todayBadgeExtent = 32;

  int get _todayIndex {
    var max = 0;
    for (var i = 1; i < trend.length; i++) {
      if (trend[i] > trend[max]) max = i;
    }
    return max;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 192,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TitanClubTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TitanClubTheme.cardStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WEEKLY VOLUME TREND',
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(letterSpacing: 1.6, fontSize: 11),
          ),
          const Spacer(),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < trend.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isToday = i == _todayIndex;
                          final barArea = constraints.maxHeight -
                              (isToday ? _todayBadgeExtent : 0.0);
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (isToday)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF20242C),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: TitanClubTheme.goldDeep
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Text(
                                    todayLabel,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          letterSpacing: 0,
                                          fontWeight: FontWeight.w500,
                                          color: TitanClubTheme.textPrimary,
                                        ),
                                  ),
                                ),
                                Container(
                                  height:
                                      (barArea * trend[i]).clamp(0.0, barArea),
                                  decoration: BoxDecoration(
                                    color: isToday
                                        ? TitanClubTheme.goldDeep.withValues(alpha: 0.85)
                                        : const Color(0xFF272C36),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(3),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
