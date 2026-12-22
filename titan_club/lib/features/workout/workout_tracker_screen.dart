import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/titan_theme.dart';
import 'workout_bloc.dart';

class WorkoutTrackerScreen extends StatelessWidget {
  const WorkoutTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => WorkoutCubit()),
        BlocProvider(create: (_) => RestTimerCubit()..start()),
      ],
      child: const _WorkoutTrackerView(),
    );
  }
}

class _WorkoutTrackerView extends StatelessWidget {
  const _WorkoutTrackerView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TitanClubTheme.canvas,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: BlocBuilder<WorkoutCubit, WorkoutState>(
                builder: (context, state) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SessionHeader(onClose: () => context.pop()),
                        const SizedBox(height: 20),
                        Text(
                          state.exerciseName,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          state.isSessionComplete
                              ? 'All ${state.sets.length} sets complete'
                              : 'Set ${state.activeSetIndex + 1} of ${state.sets.length}'
                                  ' • Target: ${state.activeSet?.weightLbs ?? 0} lbs',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 24),
                        const _RestTimerCard(),
                        const SizedBox(height: 24),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "TODAY'S SETS",
                            style: TextStyle(
                              color: TitanClubTheme.textSecondary,
                              fontSize: 12,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ..._buildSets(context, state),
                        const SizedBox(height: 24),
                        _VolumeProgressionCard(state: state),
                      ],
                    ),
                  );
                },
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _FinishExerciseBar(
                onFinish: () => _finishExercise(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _finishExercise(BuildContext context) {
    context.read<WorkoutCubit>().finishExercise();
    final volume = context.read<WorkoutCubit>().state.thisWeekVolume;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Exercise finished • ${(volume / 1000).toStringAsFixed(1)}k lbs logged',
          ),
        ),
      );
    Future<void>.delayed(const Duration(milliseconds: 600), () {
      if (context.mounted && context.canPop()) context.pop();
    });
  }

  List<Widget> _buildSets(BuildContext context, WorkoutState state) {
    return [
      for (var i = 0; i < state.sets.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _SetCard(
            index: i,
            key: ValueKey('set_$i-${state.sets[i].isCompleted}-${state.activeSetIndex}'),
          ),
        ),
    ];
  }
}

class _SessionHeader extends StatelessWidget {
  const _SessionHeader({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onClose,
          icon: const Icon(Icons.close, size: 26),
          color: TitanClubTheme.textSecondary,
        ),
        Expanded(
          child: Text(
            'TITAN CLUB',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: TitanClubTheme.gold,
                  letterSpacing: 4,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.more_horiz, size: 26),
          color: TitanClubTheme.textSecondary,
        ),
      ],
    );
  }
}

class _RestTimerCard extends StatelessWidget {
  const _RestTimerCard();

  String _format(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: TitanClubTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TitanClubTheme.cardStroke),
        boxShadow: const [
          BoxShadow(color: Color.fromRGBO(229, 193, 112, 0.05), blurRadius: 40),
        ],
      ),
      child: BlocBuilder<RestTimerCubit, int>(
        builder: (context, seconds) {
          return Column(
            children: [
              const Text(
                'REST TIMER',
                style: TextStyle(
                  color: TitanClubTheme.textFaint,
                  fontSize: 12,
                  letterSpacing: 3.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _format(seconds),
                style: const TextStyle(
                  color: TitanClubTheme.gold,
                  fontSize: 64,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -1.2,
                  shadows: [
                    Shadow(color: Color.fromRGBO(229, 193, 112, 0.45), blurRadius: 24),
                    Shadow(color: Color.fromRGBO(229, 193, 112, 0.15), blurRadius: 48),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RoundControlButton(
                    icon: Icons.remove,
                    onTap: () => context.read<RestTimerCubit>().subtractFifteen(),
                  ),
                  const SizedBox(width: 20),
                  OutlinedButton.icon(
                    onPressed: () => context.read<RestTimerCubit>().skipRest(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: TitanClubTheme.gold,
                      side: const BorderSide(color: TitanClubTheme.gold),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 12,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    icon: const Icon(Icons.skip_next, size: 18),
                    label: const Text('SKIP REST'),
                  ),
                  const SizedBox(width: 20),
                  _RoundControlButton(
                    icon: Icons.add,
                    onTap: () => context.read<RestTimerCubit>().addFifteen(),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RoundControlButton extends StatelessWidget {
  const _RoundControlButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: TitanClubTheme.cardStroke),
        ),
        child: Icon(icon, size: 22, color: TitanClubTheme.textPrimary),
      ),
    );
  }
}

class _SetCard extends StatelessWidget {
  const _SetCard({required this.index, super.key});

  final int index;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkoutCubit, WorkoutState>(
      builder: (context, state) {
        final set = state.sets[index];
        final isActive = index == state.activeSetIndex;

        if (isActive) {
          return _ActiveSetCard(setNumber: index + 1, target: set);
        }

        if (set.isCompleted) {
          return _CompletedSetCard(setNumber: index + 1, set: set);
        }

        return _PendingSetCard(setNumber: index + 1, set: set);
      },
    );
  }
}

class _BaseSetCard extends StatelessWidget {
  const _BaseSetCard({
    required this.child,
    this.borderColor = TitanClubTheme.cardStroke,
    this.accentStrip = false,
    this.opacity = 1,
  });

  final Widget child;
  final Color borderColor;
  final bool accentStrip;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        decoration: BoxDecoration(
          color: TitanClubTheme.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            if (accentStrip)
              const Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 3,
                child: ColoredBox(color: TitanClubTheme.goldDeep),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletedSetCard extends StatelessWidget {
  const _CompletedSetCard({required this.setNumber, required this.set});

  final int setNumber;
  final LoggedSet set;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<WorkoutCubit>().toggleSet(setNumber - 1),
      child: _BaseSetCard(
        accentStrip: true,
        borderColor: TitanClubTheme.cardStroke,
        opacity: 0.85,
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color.fromRGBO(229, 193, 112, 0.12),
              ),
              child: const Icon(Icons.check, size: 16, color: TitanClubTheme.gold),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SET $setNumber',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: TitanClubTheme.textPrimary,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text('${set.weightLbs} lbs',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            Text.rich(
              TextSpan(
                text: '${set.reps}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 18,
                    ),
                children: const [
                  TextSpan(
                    text: ' reps',
                    style: TextStyle(
                      color: TitanClubTheme.textFaint,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingSetCard extends StatelessWidget {
  const _PendingSetCard({required this.setNumber, required this.set});

  final int setNumber;
  final LoggedSet set;

  @override
  Widget build(BuildContext context) {
    return _BaseSetCard(
      opacity: 0.5,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: TitanClubTheme.cardStroke),
            ),
            child: Text(
              '$setNumber',
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: TitanClubTheme.textFaint),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SET $setNumber',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: TitanClubTheme.textPrimary),
                ),
                const SizedBox(height: 2),
                Text('Target: ${set.weightLbs} lbs',
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          Text(
            '${set.reps} reps',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontSize: 18, color: TitanClubTheme.textFaint),
          ),
        ],
      ),
    );
  }
}

class _ActiveSetCard extends StatefulWidget {
  const _ActiveSetCard({required this.setNumber, required this.target});

  final int setNumber;
  final LoggedSet target;

  @override
  State<_ActiveSetCard> createState() => _ActiveSetCardState();
}

class _ActiveSetCardState extends State<_ActiveSetCard> {
  late final TextEditingController _weightController =
      TextEditingController(text: '${widget.target.weightLbs}');
  late final TextEditingController _repsController =
      TextEditingController(text: '${widget.target.reps}');

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  void _save() {
    final weight = int.tryParse(_weightController.text.trim()) ??
        widget.target.weightLbs;
    final reps =
        int.tryParse(_repsController.text.trim()) ?? widget.target.reps;

    FocusScope.of(context).unfocus();
    context.read<WorkoutCubit>().logActiveSet(weightLbs: weight, reps: reps);
    context.read<RestTimerCubit>().restart();
  }

  @override
  Widget build(BuildContext context) {
    return _BaseSetCard(
      accentStrip: true,
      borderColor: TitanClubTheme.goldDeep,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: TitanClubTheme.goldDeep),
              color: TitanClubTheme.canvas,
            ),
            child: Text(
              '${widget.setNumber}',
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: TitanClubTheme.gold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _LogField(
              controller: _weightController,
              unitLabel: 'LBS',
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _LogField(
              controller: _repsController,
              unitLabel: 'REPS',
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _save,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: TitanClubTheme.goldDeep,
              ),
              child: const Icon(Icons.done, size: 22, color: Color(0xFF141005)),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogField extends StatelessWidget {
  const _LogField({
    required this.controller,
    required this.unitLabel,
    required this.inputFormatters,
  });

  final TextEditingController controller;
  final String unitLabel;
  final List<TextInputFormatter> inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.left,
          inputFormatters: inputFormatters,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 18,
              ),
          decoration: InputDecoration(
            isDense: true,
            counterText: '',
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: TitanClubTheme.cardStroke),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: TitanClubTheme.gold),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          unitLabel,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(letterSpacing: 1),
        ),
      ],
    );
  }
}

class _VolumeProgressionCard extends StatelessWidget {
  const _VolumeProgressionCard({required this.state});

  final WorkoutState state;

  static const double _todayBadgeExtent = 32;

  static const List<String> _labels = ['W1', 'W2', 'W3', 'W4', 'THIS WK'];

  String _formatVolume(int volume) =>
      '${(volume / 1000).toStringAsFixed(1)}k';

  @override
  Widget build(BuildContext context) {
    final bars = state.weeklyBars;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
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
              const Flexible(
                child: Text(
                  'VOLUME PROGRESSION (DEADLIFT)',
                  style: TextStyle(
                    color: TitanClubTheme.textSecondary,
                    fontSize: 11,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                state.volumeDeltaLabel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: TitanClubTheme.gold,
                      fontSize: 18,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 128,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    for (var i = 1; i <= 3; i++)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: constraints.maxHeight * (i / 4),
                        child: Container(
                          height: 1,
                          color: TitanClubTheme.cardStroke.withValues(alpha: 0.5),
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < bars.length; i++)
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 5),
                               child: Column(
                                 mainAxisAlignment: MainAxisAlignment.end,
                                 children: [
                                   if (i == bars.length - 1)
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 6),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF20242C),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                            color: TitanClubTheme.goldDeep
                                                .withValues(alpha: 0.4),
                                          ),
                                        ),
                                        child: Text(
                                          _formatVolume(state.thisWeekVolume),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color:
                                                    TitanClubTheme.textPrimary,
                                                letterSpacing: 0,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      ),
                                    ),
                                  Container(
                                    height: ((constraints.maxHeight -
                                                (i == bars.length - 1
                                                    ? _todayBadgeExtent
                                                    : 0.0)) *
                                            bars[i])
                                        .clamp(0.0, constraints.maxHeight),
                                    decoration: BoxDecoration(
                                      color: i == bars.length - 1
                                          ? const Color.fromRGBO(
                                              229, 193, 112, 0.30)
                                          : const Color(0xFF272C36),
                                      borderRadius:
                                          const BorderRadius.vertical(
                                        top: Radius.circular(3),
                                      ),
                                      border: Border(
                                        top: i == bars.length - 1
                                            ? const BorderSide(
                                                width: 2,
                                                color: TitanClubTheme.gold)
                                            : BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < _labels.length; i++)
                Text(
                  _labels[i],
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(letterSpacing: 0.8),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FinishExerciseBar extends StatelessWidget {
  const _FinishExerciseBar({required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromRGBO(10, 11, 14, 0),
            Color.fromRGBO(10, 11, 14, 0.95),
            TitanClubTheme.canvas,
          ],
          stops: [0, 0.35, 1],
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: onFinish,
          icon: const Icon(Icons.flag, size: 18),
          label: const Text('FINISH EXERCISE'),
        ),
      ),
    );
  }
}
