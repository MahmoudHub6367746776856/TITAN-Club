import 'package:equatable/equatable.dart';

class WorkoutExercise extends Equatable {
  final String name;
  final String sets;

  const WorkoutExercise({required this.name, required this.sets});

  @override
  List<Object?> get props => [name, sets];
}

class HomeDashboardData extends Equatable {
  final String userName;
  final String membershipId;
  final String tier;
  final int busyPercent;
  final String busySummary;
  final String busyDetail;
  final String workoutTitle;
  final int workoutDurationMinutes;
  final List<WorkoutExercise> workoutPlan;

  /// Relative heights (0..1) for the weekly volume trend preview bars.
  final List<double> weeklyVolumeTrend;
  final String todayVolumeLabel;

  const HomeDashboardData({
    required this.userName,
    required this.membershipId,
    required this.tier,
    required this.busyPercent,
    required this.busySummary,
    required this.busyDetail,
    required this.workoutTitle,
    required this.workoutDurationMinutes,
    required this.workoutPlan,
    required this.weeklyVolumeTrend,
    required this.todayVolumeLabel,
  });

  @override
  List<Object?> get props => [
        userName,
        membershipId,
        tier,
        busyPercent,
        busySummary,
        busyDetail,
        workoutTitle,
        workoutDurationMinutes,
        workoutPlan,
        weeklyVolumeTrend,
        todayVolumeLabel,
      ];
}

abstract class HomeRepository {
  Future<HomeDashboardData> getHomeDashboard();
}

/// Mock-backed repository. Swap with a SQLite/REST implementation later; the
/// UI and blocs only depend on the [HomeRepository] contract.
class MockHomeRepository implements HomeRepository {
  const MockHomeRepository();

  @override
  Future<HomeDashboardData> getHomeDashboard() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    return const HomeDashboardData(
      userName: 'Titan',
      membershipId: 'TC-84920',
      tier: 'ELITE TIER',
      busyPercent: 38,
      busySummary: 'Ideal Time to Train',
      busyDetail:
          'Squat racks and primary benches are currently available. Peak hours begin at 17:00.',
      workoutTitle: 'Hypertrophy Chest & Back',
      workoutDurationMinutes: 65,
      workoutPlan: [
        WorkoutExercise(name: 'Bench Press', sets: '4 x 8-10'),
        WorkoutExercise(name: 'Pull-Ups', sets: '4 x 10-12'),
        WorkoutExercise(name: 'Incline DB Press', sets: '3 x 12'),
      ],
      weeklyVolumeTrend: [0.40, 0.60, 0.30, 0.85, 0.10, 0.50, 0.20],
      todayVolumeLabel: 'Today: 12.4k lbs',
    );
  }
}
