import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

const String kMetricRangeOneMonth = '1M';
const String kMetricRangeThreeMonths = '3M';
const String kMetricRangeYearToDate = 'YTD';

const List<String> kMetricRanges = [
  kMetricRangeOneMonth,
  kMetricRangeThreeMonths,
  kMetricRangeYearToDate,
];

/// A body-composition window (weight in lbs + cumulative lean-mass gain %)
/// shown for the currently selected time-range chip.
class BodyCompositionSeries extends Equatable {
  const BodyCompositionSeries({
    required this.labels,
    required this.bodyWeight,
    required this.leanMass,
  });

  final List<String> labels;
  final List<double> bodyWeight;
  final List<double> leanMass;

  double get latestWeight => bodyWeight.last;

  String get weightLabel => latestWeight.toStringAsFixed(1);

  String get leanMassLabel {
    final delta = leanMass.last - leanMass.first;
    return '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)}%';
  }

  @override
  List<Object?> get props => [labels, bodyWeight, leanMass];
}

const Map<String, BodyCompositionSeries> kBodyCompositionByRange = {
  kMetricRangeOneMonth: BodyCompositionSeries(
    labels: ['W1', 'W2', 'W3', 'W4'],
    bodyWeight: [185.4, 184.9, 184.5, 184.2],
    leanMass: [2.0, 2.15, 2.3, 2.4],
  ),
  kMetricRangeThreeMonths: BodyCompositionSeries(
    labels: ['AUG', 'SEP', 'OCT'],
    bodyWeight: [186.1, 185.2, 184.2],
    leanMass: [1.0, 1.5, 2.4],
  ),
  kMetricRangeYearToDate: BodyCompositionSeries(
    labels: ['FEB', 'APR', 'JUN', 'AUG', 'OCT'],
    bodyWeight: [188.9, 187.4, 186.0, 185.0, 184.2],
    leanMass: [0.0, 0.6, 1.2, 1.8, 2.4],
  ),
};

class ActivityEntry extends Equatable {
  const ActivityEntry({
    required this.title,
    required this.timestampLabel,
    required this.icon,
  });

  final String title;
  final String timestampLabel;
  final IconData icon;

  @override
  List<Object?> get props => [title, timestampLabel, icon];
}

const List<ActivityEntry> kRecentActivity = [
  ActivityEntry(
    title: 'Strength Conditioning',
    timestampLabel: 'TODAY, 06:30 AM',
    icon: Icons.fitness_center,
  ),
  ActivityEntry(
    title: 'Fuel Bar Purchase',
    timestampLabel: 'YESTERDAY, 08:15 AM',
    icon: Icons.local_bar,
  ),
  ActivityEntry(
    title: 'Recovery Session',
    timestampLabel: 'OCT 12, 17:00 PM',
    icon: Icons.spa,
  ),
];

class AnalyticsState extends Equatable {
  const AnalyticsState({
    this.membershipTier = 'Titan Reserve VIP',
    this.memberSinceLabel = 'Member since 2021',
    this.nextRenewalLabel = 'Oct 2024',
    this.lockerNumber = 104,
    this.isLockerUnlocked = false,
    this.guestPassesAvailable = 3,
    this.guestPassesTotal = 5,
    this.guestPassesUsed = 2,
    this.selectedRange = kMetricRangeOneMonth,
  });

  final String membershipTier;
  final String memberSinceLabel;
  final String nextRenewalLabel;
  final int lockerNumber;
  final bool isLockerUnlocked;
  final int guestPassesAvailable;
  final int guestPassesTotal;
  final int guestPassesUsed;
  final String selectedRange;

  String get lockerStatusLabel =>
      'Locker #$lockerNumber ${isLockerUnlocked ? 'Unlocked' : 'Active'}';

  String get lockerActionLabel => isLockerUnlocked ? 'LOCK NOW' : 'UNLOCK NOW';

  bool get canIssueGuestPass => guestPassesAvailable > 0;

  BodyCompositionSeries get compositionSeries =>
      kBodyCompositionByRange[selectedRange] ??
      kBodyCompositionByRange[kMetricRangeOneMonth]!;

  AnalyticsState copyWith({
    bool? isLockerUnlocked,
    int? guestPassesAvailable,
    int? guestPassesUsed,
    String? selectedRange,
  }) {
    return AnalyticsState(
      membershipTier: membershipTier,
      memberSinceLabel: memberSinceLabel,
      nextRenewalLabel: nextRenewalLabel,
      lockerNumber: lockerNumber,
      isLockerUnlocked: isLockerUnlocked ?? this.isLockerUnlocked,
      guestPassesAvailable:
          guestPassesAvailable ?? this.guestPassesAvailable,
      guestPassesTotal: guestPassesTotal,
      guestPassesUsed: guestPassesUsed ?? this.guestPassesUsed,
      selectedRange: selectedRange ?? this.selectedRange,
    );
  }

  factory AnalyticsState.fromJson(Map<String, dynamic> json) {
    return AnalyticsState(
      isLockerUnlocked: json['lockerUnlocked'] as bool? ?? false,
      guestPassesAvailable:
          (json['guestAvailable'] as num?)?.toInt() ?? 3,
      guestPassesUsed: (json['guestUsed'] as num?)?.toInt() ?? 2,
      selectedRange:
          json['range'] as String? ?? kMetricRangeOneMonth,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'lockerUnlocked': isLockerUnlocked,
        'guestAvailable': guestPassesAvailable,
        'guestUsed': guestPassesUsed,
        'range': selectedRange,
      };

  @override
  List<Object?> get props => [
        membershipTier,
        memberSinceLabel,
        nextRenewalLabel,
        lockerNumber,
        isLockerUnlocked,
        guestPassesAvailable,
        guestPassesTotal,
        guestPassesUsed,
        selectedRange,
      ];
}

/// Member profile/locker state persisted to the local database via
/// HydratedCubit so unlocks and issued passes survive app restarts.
class AnalyticsBloc extends HydratedCubit<AnalyticsState> {
  AnalyticsBloc() : super(const AnalyticsState());

  @override
  String get id => 'member_analytics';

  void toggleLocker() {
    emit(state.copyWith(isLockerUnlocked: !state.isLockerUnlocked));
  }

  void selectMetricRange(String range) {
    if (!kMetricRanges.contains(range)) return;
    emit(state.copyWith(selectedRange: range));
  }

  /// Consumes one of the monthly allowances; no-op when exhausted.
  void issueGuestPass() {
    if (!state.canIssueGuestPass) return;
    emit(
      state.copyWith(
        guestPassesAvailable: state.guestPassesAvailable - 1,
        guestPassesUsed: state.guestPassesUsed + 1,
      ),
    );
  }

  @override
  AnalyticsState fromJson(Map<String, dynamic> json) =>
      AnalyticsState.fromJson(json);

  @override
  Map<String, dynamic> toJson(AnalyticsState state) => state.toJson();
}
