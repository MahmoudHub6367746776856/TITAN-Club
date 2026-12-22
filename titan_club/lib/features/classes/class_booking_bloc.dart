import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class ClassSession extends Equatable {
  const ClassSession({
    required this.id,
    required this.title,
    required this.description,
    required this.timeRange,
    required this.trainerName,
    required this.trainerInitials,
    required this.capacity,
    this.occupiedSeats = 0,
    this.isBooked = false,
  });

  final String id;
  final String title;
  final String description;
  final String timeRange;
  final String trainerName;
  final String trainerInitials;
  final int capacity;
  final int occupiedSeats;
  final bool isBooked;

  int get availableSeats => (capacity - occupiedSeats).clamp(0, capacity);
  bool get isFull => availableSeats <= 0;

  ClassSession copyWith({
    String? id,
    String? title,
    String? description,
    String? timeRange,
    String? trainerName,
    String? trainerInitials,
    int? capacity,
    int? occupiedSeats,
    bool? isBooked,
  }) {
    return ClassSession(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      timeRange: timeRange ?? this.timeRange,
      trainerName: trainerName ?? this.trainerName,
      trainerInitials: trainerInitials ?? this.trainerInitials,
      capacity: capacity ?? this.capacity,
      occupiedSeats: occupiedSeats ?? this.occupiedSeats,
      isBooked: isBooked ?? this.isBooked,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        timeRange,
        trainerName,
        trainerInitials,
        capacity,
        occupiedSeats,
        isBooked,
      ];
}

const List<ClassSession> kClassCatalog = [
  ClassSession(
    id: 'crossfit-power',
    title: 'CrossFit Power',
    description: 'High-intensity strength conditioning.',
    timeRange: '06:00 AM - 07:00 AM',
    trainerName: 'Maya Brooks',
    trainerInitials: 'MB',
    capacity: 15,
    occupiedSeats: 3,
  ),
  ClassSession(
    id: 'hyrox-conditioning',
    title: 'Hyrox Conditioning',
    description: 'Endurance and functional fitness.',
    timeRange: '08:00 AM - 09:30 AM',
    trainerName: 'Noah Hill',
    trainerInitials: 'NH',
    capacity: 20,
    occupiedSeats: 18,
  ),
  ClassSession(
    id: 'mobility-flow',
    title: 'Mobility & Flow',
    description: 'Active recovery and stretching.',
    timeRange: '12:00 PM - 01:00 PM',
    trainerName: 'Iris Vale',
    trainerInitials: 'IV',
    capacity: 15,
    occupiedSeats: 15,
  ),
];

const List<String> kWeekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> kWeekdayCodes = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

const List<int> kWeekdayDates = [12, 13, 14, 15, 16, 17, 18];

class ClassBookingState extends Equatable {
  const ClassBookingState({
    this.selectedDayIndex = 1,
    this.bookings = const {},
    this.statusMessage,
  });

  /// Member bookings keyed by `$dayIndex|${classId}`.
  final int selectedDayIndex;
  final Map<String, bool> bookings;
  final String? statusMessage;

  bool isBooked(int dayIndex, String classId) =>
      bookings['$dayIndex|$classId'] ?? false;

  List<ClassSession> get sessions => kClassCatalog.map((template) {
        final booked = isBooked(selectedDayIndex, template.id);
        return template.copyWith(
          occupiedSeats: template.occupiedSeats + (booked ? 1 : 0),
          isBooked: booked,
        );
      }).toList();

  String get dateHeader =>
      '${kWeekdays[selectedDayIndex]}, Oct ${kWeekdayDates[selectedDayIndex]}';

  ClassBookingState copyWith({
    int? selectedDayIndex,
    Map<String, bool>? bookings,
    String? statusMessage,
    bool clearStatus = false,
  }) {
    return ClassBookingState(
      selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
      bookings: bookings ?? this.bookings,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
    );
  }

  factory ClassBookingState.fromJson(Map<String, dynamic> json) {
    final rawBookings = json['bookings'];
    return ClassBookingState(
      selectedDayIndex: (json['day'] as num?)?.toInt() ?? 1,
      bookings: rawBookings is Map
          ? rawBookings.map((k, v) => MapEntry(k.toString(), v == true))
          : const {},
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'day': selectedDayIndex,
        'bookings': bookings,
      };

  @override
  List<Object?> get props => [selectedDayIndex, bookings, statusMessage];
}

/// Booking state persisted to the local database via HydratedCubit so reserved
/// spots survive full app restarts.
class ClassBookingBloc extends HydratedCubit<ClassBookingState> {
  ClassBookingBloc() : super(const ClassBookingState());

  @override
  String get id => 'class_booking';

  void selectDay(int index) {
    if (index < 0 || index >= kWeekdays.length) return;
    emit(state.copyWith(selectedDayIndex: index, clearStatus: true));
  }

  void nextDay() => selectDay((state.selectedDayIndex + 1) % kWeekdays.length);

  void previousDay() => selectDay(
        (state.selectedDayIndex - 1 + kWeekdays.length) % kWeekdays.length,
      );

  void bookSpot(String classId) {
    final day = state.selectedDayIndex;
    if (state.isBooked(day, classId)) return;

    final template =
        kClassCatalog.firstWhere((c) => c.id == classId);
    if (template.availableSeats - 1 < 0) return;

    final bookings = {...state.bookings, '$day|$classId': true};
    emit(
      state.copyWith(
        bookings: bookings,
        statusMessage: '${template.title} booked successfully.',
      ),
    );
  }

  void joinWaitlist(String classId) {
    final template = kClassCatalog.firstWhere((c) => c.id == classId);
    emit(
      state.copyWith(
        statusMessage: 'You joined the waitlist for ${template.title}.',
      ),
    );
  }

  void cancelSpot(String classId) {
    final day = state.selectedDayIndex;
    final key = '$day|$classId';
    if (!state.isBooked(day, classId)) return;

    final bookings = {...state.bookings}..remove(key);
    final template = kClassCatalog.firstWhere((c) => c.id == classId);
    emit(
      state.copyWith(
        bookings: bookings,
        statusMessage: '${template.title} reservation cancelled.',
      ),
    );
  }

  void dismissStatus() => emit(state.copyWith(clearStatus: true));

  @override
  ClassBookingState fromJson(Map<String, dynamic> json) =>
      ClassBookingState.fromJson(json);

  @override
  Map<String, dynamic> toJson(ClassBookingState state) => state.toJson();
}
