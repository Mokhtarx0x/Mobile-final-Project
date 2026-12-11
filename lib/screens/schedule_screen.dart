import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/schedule_item.dart';
import '../services/schedule_service.dart';

/// 100% offline class schedule manager powered by Hive.
///
/// Supports Add, Edit, and Delete operations in Airplane Mode with day badges,
/// weekday filtering, and font-scale-safe modal bottom sheets.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({
    super.key,
    required this.scheduleService,
  });

  final ScheduleService scheduleService;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  String _selectedDayFilter = 'All';

  Future<void> _openClassSheet({
    dynamic existingKey,
    ScheduleItem? existingItem,
  }) async {
    final isEditing = existingItem != null;
    final courseController =
        TextEditingController(text: existingItem?.courseName ?? '');
    final timeController =
        TextEditingController(text: existingItem?.time ?? '');
    final roomController =
        TextEditingController(text: existingItem?.room ?? '');
    var selectedDay = existingItem?.day ??
        (_selectedDayFilter != 'All' ? _selectedDayFilter : kWeekDays.first);
    if (!kWeekDays.contains(selectedDay)) {
      selectedDay = kWeekDays.first;
    }

    final formKey = GlobalKey<FormState>();

    final result = await showModalBottomSheet<ScheduleItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            final theme = Theme.of(context);

            return Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isEditing ? 'Edit Class' : 'Add Class',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Saved locally on your device for offline access.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: courseController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Course Name',
                          hintText: 'e.g. Mobile Computing',
                          prefixIcon: Icon(Icons.menu_book_rounded),
                        ),
                        validator: (value) {
                          if ((value ?? '').trim().isEmpty) {
                            return 'Please enter the course name.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: selectedDay,
                        decoration: const InputDecoration(
                          labelText: 'Day of Week',
                          prefixIcon: Icon(Icons.today_rounded),
                        ),
                        items: kWeekDays
                            .map(
                              (day) => DropdownMenuItem<String>(
                                value: day,
                                child: Text(day),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setSheetState(() => selectedDay = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: timeController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Time',
                          hintText: 'e.g. 10:00 AM - 11:30 AM',
                          prefixIcon: const Icon(Icons.schedule_rounded),
                          suffixIcon: IconButton(
                            tooltip: 'Pick start time',
                            icon: const Icon(Icons.access_time_filled_rounded),
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime:
                                    const TimeOfDay(hour: 9, minute: 0),
                              );
                              if (picked != null && context.mounted) {
                                timeController.text = picked.format(context);
                              }
                            },
                          ),
                        ),
                        validator: (value) {
                          if ((value ?? '').trim().isEmpty) {
                            return 'Please enter the class time.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: roomController,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Room / Hall',
                          hintText: 'e.g. Lab C-204',
                          prefixIcon: Icon(Icons.meeting_room_outlined),
                        ),
                        validator: (value) {
                          if ((value ?? '').trim().isEmpty) {
                            return 'Please enter the room or hall.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(sheetContext).pop(),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () {
                                if (!(formKey.currentState?.validate() ??
                                    false)) {
                                  return;
                                }
                                Navigator.of(sheetContext).pop(
                                  ScheduleItem(
                                    courseName: courseController.text.trim(),
                                    day: selectedDay,
                                    time: timeController.text.trim(),
                                    room: roomController.text.trim(),
                                  ),
                                );
                              },
                              child: Text(isEditing ? 'Save Changes' : 'Add'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    courseController.dispose();
    timeController.dispose();
    roomController.dispose();

    if (result == null) return;

    if (isEditing) {
      await widget.scheduleService.updateClass(existingKey, result);
    } else {
      await widget.scheduleService.addClass(result);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEditing
              ? 'Updated ${result.courseName} offline.'
              : 'Added ${result.courseName} offline.',
        ),
      ),
    );
  }

  Future<void> _deleteClass(dynamic key, ScheduleItem item) async {
    await widget.scheduleService.deleteClass(key);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed ${item.courseName} from schedule.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filterOptions = <String>['All', ...kWeekDays];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Class Schedule'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'schedule-fab',
        onPressed: () => _openClassSheet(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Class'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.offline_pin_rounded,
                    color: colorScheme.onTertiaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Offline Ready • Stored locally on device (works in Airplane Mode)',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onTertiaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: filterOptions.map((day) {
                final isSelected = _selectedDayFilter == day;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(day),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() => _selectedDayFilter = day);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<Box<ScheduleItem>>(
              valueListenable: widget.scheduleService.listenable(),
              builder: (context, _, __) {
                final entries = widget.scheduleService
                    .getEntries(dayFilter: _selectedDayFilter);

                if (entries.isEmpty) {
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_note_outlined,
                            size: 64,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _selectedDayFilter == 'All'
                                ? 'No Classes Scheduled'
                                : 'No Classes on $_selectedDayFilter',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap "Add Class" below to save your timetable locally. Everything works offline.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final item = entry.value;

                    return Card(
                      elevation: 0,
                      color: colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: colorScheme.outlineVariant),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colorScheme.secondaryContainer,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          item.day,
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            color: colorScheme
                                                .onSecondaryContainer,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _openClassSheet(
                                    existingKey: entry.key,
                                    existingItem: item,
                                  ),
                                  tooltip: 'Edit class',
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _deleteClass(entry.key, item),
                                  tooltip: 'Delete class',
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: colorScheme.error,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.courseName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.schedule_rounded,
                                      size: 18,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        item.time,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 18,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        item.room,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
