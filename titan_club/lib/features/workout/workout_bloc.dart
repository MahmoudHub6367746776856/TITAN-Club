import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
class LoggedSet extends Equatable {
  const LoggedSet({
    required this.weightLbs,
    required this.reps,
    this.isCompleted = false,
  });

  final int weightLbs;
  final int reps;
  final bool isCompleted;

  int get volume => weightLbs * reps;

  LoggedSet copyWith({int? weightLbs, int? reps, bool? isCompleted}) {
    return LoggedSet(
      weightLbs: weightLbs ?? this.weightLbs,
      reps: reps ?? this.reps,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  factory LoggedSet.fromJson(Map<String, dynamic> json) {
    return LoggedSet(
      weightLbs: (json['w'] as num?)?.toInt() ?? 0,
      reps: (json['r'] as num?)?.toInt() ?? 0,
      isCompleted: json['done'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'w': weightLbs,
        'r': reps,
        'done': isCompleted,
      };

  @override
  List<Object?> get props => [weightLbs, reps, isCompleted];
}

class WorkoutState extends Equatable {
  const WorkoutState({
    this.exerciseName = 'Barbell Deadlift',
    this.sets = const [
      LoggedSet(weightLbs: 275, reps: 8, isCompleted: true),
      LoggedSet(weightLbs: 295, reps: 8, isCompleted: true),
      LoggedSet(weightLbs: 315, reps: 8),
      LoggedSet(weightLbs: 315, reps: 8),
    ],
    this.activeSetIndex = 2,
    this.weekHistory = const [5200, 5600, 6100, 6320],
  });

  static const int totalSets = 4;

  final String exerciseName;
  final List<LoggedSet> sets;
  final int activeSetIndex;

  /// Volume (lbs) lifted in W1..W4 of the current deadlift cycle.
  final List<int> weekHistory;

  bool get isSessionComplete => activeSetIndex >= sets.length;

  LoggedSet? get activeSet =>
      activeSetIndex < sets.length ? sets[activeSetIndex] : null;

  int get completedCount => sets.where((s) => s.isCompleted).length;

  int get thisWeekVolume =>
      sets.where((s) => s.isCompleted).fold(0, (sum, s) => sum + s.volume);

  String get volumeDeltaLabel {
    if (weekHistory.isEmpty || weekHistory.last <= 0) return '+0%';
    final delta = ((thisWeekVolume - weekHistory.last) / weekHistory.last * 100)
        .round();
    return '${delta >= 0 ? '+' : ''}$delta%';
  }

  List<double> get weeklyBars {
    final values = [...weekHistory, thisWeekVolume];
    final max = values.fold<int>(1, (m, v) => v > m ? v : m);
    return values.map((v) => (v / max).clamp(0.05, 1.0)).toList();
  }

  WorkoutState copyWith({
    String? exerciseName,
    List<LoggedSet>? sets,
    int? activeSetIndex,
    List<int>? weekHistory,
  }) {
    return WorkoutState(
      exerciseName: exerciseName ?? this.exerciseName,
      sets: sets ?? this.sets,
      activeSetIndex: activeSetIndex ?? this.activeSetIndex,
      weekHistory: weekHistory ?? this.weekHistory,
    );
  }

  factory WorkoutState.fromJson(Map<String, dynamic> json) {
    return WorkoutState(
      exerciseName: json['exercise'] as String? ?? 'Barbell Deadlift',
      sets: ((json['sets'] as List<dynamic>?) ?? const [])
          .map((e) => LoggedSet.fromJson(e as Map<String, dynamic>))
          .toList(),
      activeSetIndex: (json['activeIndex'] as num?)?.toInt() ?? 2,
      weekHistory: ((json['weeks'] as List<dynamic>?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'exercise': exerciseName,
        'sets': sets.map((s) => s.toJson()).toList(),
        'activeIndex': activeSetIndex,
        'weeks': weekHistory,
      };

  @override
  List<Object?> get props =>
      [exerciseName, sets, activeSetIndex, weekHistory];
}

/// Session state persisted to the local database via HydratedCubit so logged
/// sets survive full app restarts.
class WorkoutCubit extends HydratedCubit<WorkoutState> {
  WorkoutCubit() : super(const WorkoutState());

  @override
  String get id => 'workout_session';

  void logActiveSet({required int weightLbs, required int reps}) {
    final index = state.activeSetIndex;
    if (state.isSessionComplete) return;

    final sets = [...state.sets];
    sets[index] = sets[index].copyWith(
      weightLbs: weightLbs,
      reps: reps,
      isCompleted: true,
    );

    emit(
      state.copyWith(
        sets: sets,
        activeSetIndex: index + 1,
      ),
    );
  }

  void toggleSet(int index) {
    if (index < 0 || index >= state.sets.length) return;

    final sets = [...state.sets];
    final wasCompleted = sets[index].isCompleted;
    sets[index] = sets[index].copyWith(isCompleted: !wasCompleted);

    var nextActive = state.activeSetIndex;
    if (!wasCompleted) {
      if (index >= nextActive) nextActive = (index + 1).clamp(0, state.sets.length);
    } else if (index < nextActive) {
      nextActive = index;
    }

    emit(state.copyWith(sets: sets, activeSetIndex: nextActive));
  }

  void finishExercise() {
    final sets = [
      for (final (i, s) in state.sets.indexed)
        i < state.activeSetIndex ? s : s.copyWith(isCompleted: true),
    ];
    emit(
      state.copyWith(
        sets: sets,
        activeSetIndex: state.sets.length,
      ),
    );
  }

  void resetSession() => emit(const WorkoutState());

  @override
  WorkoutState fromJson(Map<String, dynamic> json) =>
      WorkoutState.fromJson(json);

  @override
  Map<String, dynamic> toJson(WorkoutState state) => state.toJson();
}

class RestTimerCubit extends Cubit<int> {
  RestTimerCubit({this.baseDurationSeconds = 105}) : super(baseDurationSeconds);

  final int baseDurationSeconds;
  Timer? _ticker;

  bool get isRunning => _ticker != null && _ticker!.isActive;

  void start() {
    _ticker?.cancel();
    if (state > 0) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
  }

  void restart() {
    _ticker?.cancel();
    emit(baseDurationSeconds);
    start();
  }

  void addFifteen() {
    final next = (state + 15).clamp(0, 600);
    emit(next);
    if (!isRunning && next > 0) start();
  }

  void subtractFifteen() {
    final next = (state - 15).clamp(0, 600);
    emit(next);
    if (next == 0) _ticker?.cancel();
  }

  void skipRest() {
    _ticker?.cancel();
    emit(0);
  }

  void _tick() {
    if (state <= 1) {
      _ticker?.cancel();
      emit(0);
      return;
    }
    emit(state - 1);
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
