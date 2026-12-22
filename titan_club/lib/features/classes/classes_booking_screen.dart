import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/titan_theme.dart';
import 'class_booking_bloc.dart';

class ClassesBookingScreen extends StatelessWidget {
  const ClassesBookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ClassBookingBloc(),
      child: const _ClassesBookingView(),
    );
  }
}

class _ClassesBookingView extends StatelessWidget {
  const _ClassesBookingView();

  void _showStatus(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClassBookingBloc, ClassBookingState>(
      listener: (context, state) {
        if (state.statusMessage != null) {
          _showStatus(context, state.statusMessage!);
          context.read<ClassBookingBloc>().dismissStatus();
        }
      },
      builder: (context, state) {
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
                        _SelectDateHeader(
                          onPrevious: () =>
                              context.read<ClassBookingBloc>().previousDay(),
                          onNext: () =>
                              context.read<ClassBookingBloc>().nextDay(),
                        ),
                        const SizedBox(height: 16),
                        _DateSelector(selectedIndex: state.selectedDayIndex),
                        const SizedBox(height: 24),
                        Text(
                          state.dateHeader,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        for (final session in state.sessions)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _ClassCard(session: session),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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

class _SelectDateHeader extends StatelessWidget {
  const _SelectDateHeader({required this.onPrevious, required this.onNext});

  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Select Date', style: Theme.of(context).textTheme.titleLarge),
        Row(
          children: [
            _ChevronButton(icon: Icons.chevron_left, onTap: onPrevious),
            const SizedBox(width: 10),
            _ChevronButton(icon: Icons.chevron_right, onTap: onNext),
          ],
        ),
      ],
    );
  }
}

class _ChevronButton extends StatelessWidget {
  const _ChevronButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: TitanClubTheme.cardStroke),
        ),
        child: Icon(icon, size: 18, color: TitanClubTheme.textSecondary),
      ),
    );
  }
}

class _DateSelector extends StatelessWidget {
  const _DateSelector({required this.selectedIndex});

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kWeekdayCodes.length,
        itemBuilder: (context, index) {
          final isActive = index == selectedIndex;
          return GestureDetector(
            onTap: () => context.read<ClassBookingBloc>().selectDay(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 72,
              decoration: BoxDecoration(
                color: isActive
                    ? const Color.fromRGBO(229, 193, 112, 0.10)
                    : TitanClubTheme.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  width: isActive ? 2 : 1,
                  color: isActive
                      ? TitanClubTheme.gold
                      : TitanClubTheme.cardStroke,
                ),
              ),
              padding: const EdgeInsets.only(top: 14, bottom: 10),
              child: Column(
                children: [
                  Text(
                    kWeekdayCodes[index],
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(fontSize: 11),
                  ),
                  const Spacer(),
                  Text(
                    '${kWeekdayDates[index]}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 19,
                          color: isActive
                              ? TitanClubTheme.gold
                              : TitanClubTheme.textPrimary,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive
                          ? TitanClubTheme.gold
                          : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        separatorBuilder: (_, _) => const SizedBox(width: 10),
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({required this.session});

  final ClassSession session;

  static const Color _lowAvailability = Color(0xFFFFB4AB);

  @override
  Widget build(BuildContext context) {
    final lowSeats = session.availableSeats <= 2 && !session.isFull;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TitanClubTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TitanClubTheme.cardStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(229, 193, 112, 0.10),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        session.timeRange,
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(fontSize: 11),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      session.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: TitanClubTheme.canvas,
                  border: Border.all(color: TitanClubTheme.cardStroke),
                ),
                child: Text(
                  session.trainerInitials,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: TitanClubTheme.gold,
                        letterSpacing: 0,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: TitanClubTheme.cardStroke),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                Icons.group_outlined,
                size: 18,
                color:
                    lowSeats ? _lowAvailability : TitanClubTheme.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                '${session.availableSeats}/${session.capacity} Available',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: lowSeats
                          ? _lowAvailability
                          : TitanClubTheme.textSecondary,
                    ),
              ),
              const Spacer(),
              _BookButton(session: session),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookButton extends StatelessWidget {
  const _BookButton({required this.session});

  final ClassSession session;

  @override
  Widget build(BuildContext context) {
    if (session.isFull && !session.isBooked) {
      return OutlinedButton(
        onPressed: () =>
            context.read<ClassBookingBloc>().joinWaitlist(session.id),
        style: OutlinedButton.styleFrom(
          foregroundColor: TitanClubTheme.gold,
          side: const BorderSide(color: TitanClubTheme.goldDeep),
          minimumSize: const Size(120, 38),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: const Text('JOIN WAITLIST'),
      );
    }

    final bloc = context.read<ClassBookingBloc>();
    return ElevatedButton(
      onPressed: session.isBooked
          ? () => bloc.cancelSpot(session.id)
          : () => bloc.bookSpot(session.id),
      style: ElevatedButton.styleFrom(
        backgroundColor: session.isBooked
            ? TitanClubTheme.cardStroke
            : TitanClubTheme.goldDeep,
        foregroundColor: session.isBooked
            ? TitanClubTheme.textSecondary
            : const Color(0xFF141005),
        minimumSize: const Size(120, 38),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(session.isBooked ? 'BOOKED' : 'BOOK SPOT'),
    );
  }
}
