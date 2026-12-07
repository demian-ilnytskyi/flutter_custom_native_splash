import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

const double _kMaxDayTasksSectionHeight = 212;
const double _kTasksListTopPadding = 16;

class DayDetailTasksSection extends StatelessWidget {
  const DayDetailTasksSection({
    required this.tasks,
    required this.scrollController,
    required this.onTaskCompletionToggle,
    super.key,
  });

  final List<TaskItem> tasks;
  final ScrollController scrollController;
  final ValueChanged<String> onTaskCompletionToggle;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const SizedBox.shrink();
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: _kMaxDayTasksSectionHeight),
      child: AppScrollbarWidget(
        controller: scrollController,
        builder: (controller) => ListView.separated(
          controller: controller,
          shrinkWrap: true,
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.only(top: _kTasksListTopPadding, right: 12),
          itemCount: tasks.length,
          separatorBuilder: (_, __) => 4.spaceH,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return DayDetailTaskRow(
              title: task.title,
              accentColor: Color(task.colorArgb),
              isCompleted: taskEffectiveCompleted(task),
              onTap: () => onTaskCompletionToggle(task.id),
            );
          },
        ),
      ),
    );
  }
}
