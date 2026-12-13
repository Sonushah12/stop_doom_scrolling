import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/features/wellbeing/domain/schedule.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

class SchedulesPage extends StatelessWidget {
  const SchedulesPage({super.key, required this.controller});
  final WellbeingController controller;
  String time(BuildContext context, int minute) =>
      TimeOfDay(hour: minute ~/ 60, minute: minute % 60).format(context);
  Future<void> edit(BuildContext context, [BlockSchedule? rule]) async {
    final result = await showModalBottomSheet<BlockSchedule>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _ScheduleEditor(existing: rule),
    );
    if (result != null && context.mounted) {
      await runAction(context, () => controller.saveSchedule(result));
    }
  }

  @override
  Widget build(BuildContext context) => ContentPage(
    children: [
      const PageHeading(
        'Gentler routines.',
        'Let your day make space for what matters.',
      ),
      for (final schedule in controller.profile.schedules)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: BloomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      schedule.startMinute >= 1200
                          ? Icons.bedtime_outlined
                          : Icons.wb_sunny_outlined,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        schedule.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Switch.adaptive(
                      value: schedule.enabled,
                      onChanged: controller.saving
                          ? null
                          : (enabled) => runAction(
                              context,
                              () => controller.saveSchedule(
                                schedule.withEnabled(enabled),
                              ),
                            ),
                    ),
                  ],
                ),
                Text(
                  '${time(context, schedule.startMinute)} – ${time(context, schedule.endMinute)}${schedule.startMinute > schedule.endMinute ? ' · next day' : ''}',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final day in schedule.days.toList()..sort())
                      Chip(
                        label: Text(
                          [
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            'Sun',
                          ][day - 1],
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: controller.saving
                          ? null
                          : () => edit(context, schedule),
                      child: const Text('Edit routine'),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Delete ${schedule.name}',
                      onPressed: controller.saving
                          ? null
                          : () async {
                              if (await confirm(
                                    context,
                                    title: 'Remove this routine?',
                                    message:
                                        '${schedule.name} will stop pausing your chosen apps.',
                                    action: 'Remove',
                                  ) &&
                                  context.mounted) {
                                await runAction(
                                  context,
                                  () => controller.removeSchedule(schedule.id),
                                );
                              }
                            },
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      if (controller.profile.schedules.isEmpty) ...[
        const BloomCard(
          child: Column(
            children: [
              Icon(Icons.calendar_month_outlined, size: 48),
              SizedBox(height: 16),
              Text(
                'Some moments deserve your full attention.',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Create a routine for sleep, study or a quiet morning. Your selected apps will pause automatically.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
      FilledButton.icon(
        onPressed: controller.saving ? null : () => edit(context),
        icon: const Icon(Icons.add),
        label: const Text('Create a routine'),
      ),
      const SizedBox(height: 24),
      const Text(
        'All routines use your device’s local time. Overnight routines belong to the day they start. Blocking requires accessibility access and selected apps.',
      ),
    ],
  );
}

class _ScheduleEditor extends StatefulWidget {
  const _ScheduleEditor({this.existing});
  final BlockSchedule? existing;
  @override
  State<_ScheduleEditor> createState() => _ScheduleEditorState();
}

class _ScheduleEditorState extends State<_ScheduleEditor> {
  late final name = TextEditingController(
    text: widget.existing?.name ?? 'Quiet evening',
  );
  late int start = widget.existing?.startMinute ?? 1320,
      end = widget.existing?.endMinute ?? 420;
  late final days = {
    ...?widget.existing?.days,
    if (widget.existing == null) ...[1, 2, 3, 4, 5, 6, 7],
  };
  String? error;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> choose(bool isStart) async {
    final value = isStart ? start : end;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: value ~/ 60, minute: value % 60),
    );
    if (time != null && mounted) {
      setState(() {
        error = null;
        if (isStart) {
          start = time.hour * 60 + time.minute;
        } else {
          end = time.hour * 60 + time.minute;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final startLabel =
        'From ${TimeOfDay(hour: start ~/ 60, minute: start % 60).format(context)}';
    final endLabel =
        'To ${TimeOfDay(hour: end ~/ 60, minute: end % 60).format(context)}';
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.existing == null
                ? 'A little daily rhythm'
                : 'Edit your routine',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: name,
            maxLength: 32,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (error != null) setState(() => error = null);
            },
            decoration: const InputDecoration(labelText: 'Routine name'),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final stack =
                  constraints.maxWidth < 320 ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.3;
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton(
                      onPressed: () => choose(true),
                      child: Text(startLabel),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => choose(false),
                      child: Text(endLabel),
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => choose(true),
                      child: Text(startLabel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => choose(false),
                      child: Text(endLabel),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          const Text('Repeat on'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int day = 1; day <= 7; day++)
                FilterChip(
                  label: Text(
                    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day - 1],
                  ),
                  selected: days.contains(day),
                  onSelected: (selected) => setState(() {
                    error = null;
                    if (selected) {
                      days.add(day);
                    } else {
                      days.remove(day);
                    }
                  }),
                ),
            ],
          ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              if (name.text.trim().isEmpty || days.isEmpty || start == end) {
                setState(
                  () => error =
                      'Add a name, at least one day, and different start/end times.',
                );
                return;
              }
              Navigator.pop(
                context,
                BlockSchedule(
                  id:
                      widget.existing?.id ??
                      DateTime.now().microsecondsSinceEpoch.toString(),
                  name: name.text.trim(),
                  startMinute: start,
                  endMinute: end,
                  days: days,
                  enabled: widget.existing?.enabled ?? true,
                ),
              );
            },
            child: const Text('Save routine'),
          ),
        ),
      ],
    ),
  );
  }
}
