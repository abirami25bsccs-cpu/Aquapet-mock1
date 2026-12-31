import 'package:material_ui/material_ui.dart';

import '../../models/maintenance_task.dart';
import '../../services/storage/maintenance_store.dart';
import '../../services/storage/tank_store.dart';
import '../../utils/validators.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key, this.task});

  final MaintenanceTask? task;

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _frequencyController;
  late String _taskType;
  late DateTime _dueAt;
  String? _tankId;
  bool _reminderEnabled = false;
  bool _saving = false;

  static const _types = <String, String>{
    'water_change': 'Water change',
    'filter_clean': 'Filter clean',
    'test_water': 'Water test',
    'other': 'Other',
  };

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? 'Water change');
    _frequencyController = TextEditingController(text: task?.frequencyDays?.toString() ?? '');
    _taskType = _types.containsKey(task?.taskType) ? task!.taskType : 'water_change';
    _dueAt = task?.dueAt ?? DateTime.now().add(const Duration(days: 1));
    _tankId = task?.tankId;
    _reminderEnabled = task?.reminderEnabled ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _frequencyController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) {
    final date = '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    final time = TimeOfDay.fromDateTime(dt).format(context);
    return '$date  $time';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked == null || !mounted) return;
    setState(() => _dueAt = DateTime(picked.year, picked.month, picked.day, _dueAt.hour, _dueAt.minute));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_dueAt));
    if (picked == null || !mounted) return;
    setState(() => _dueAt = DateTime(_dueAt.year, _dueAt.month, _dueAt.day, picked.hour, picked.minute));
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final freqText = _frequencyController.text.trim();
    final store = MaintenanceStore.instance;
    final task = MaintenanceTask(
      id: widget.task?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      taskType: _taskType,
      dueAt: _dueAt,
      frequencyDays: freqText.isEmpty ? null : int.parse(freqText),
      tankId: _tankId,
      reminderEnabled: _reminderEnabled,
      isActive: widget.task?.isActive ?? true,
    );
    if (widget.task == null) {
      await store.addTask(task);
    } else {
      await store.updateTask(task);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.task == null ? 'Task added' : 'Task updated')));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tanks = TankStore.instance.tanks;
    final editing = widget.task != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit task' : 'Add care task')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Text(editing ? 'Update care task' : 'Schedule aquarium care', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('Set a due date and repeat frequency so maintenance stays on track.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    initialValue: _taskType,
                    decoration: const InputDecoration(labelText: 'Task type', prefixIcon: Icon(Icons.category_outlined)),
                    items: _types.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                    onChanged: (value) {
                      final type = value ?? 'other';
                      setState(() {
                        _taskType = type;
                        if (_titleController.text.trim().isEmpty || _types.containsKey(_taskType) && _titleController.text.trim() == _types[_taskType]) {
                          _titleController.text = _types[type]!;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Task title', prefixIcon: Icon(Icons.task_outlined)),
                    validator: (v) => Validators.requiredText(v, label: 'Task title'),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Due date & time', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(_formatDate(_dueAt), style: text.bodyLarge),
                              TextButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today_outlined), label: const Text('Date')),
                              TextButton.icon(onPressed: _pickTime, icon: const Icon(Icons.schedule_outlined), label: const Text('Time')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _frequencyController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Repeat every (days, optional)', hintText: 'e.g. 7 for weekly', prefixIcon: Icon(Icons.repeat)),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final n = int.tryParse(v.trim());
                      if (n == null || n < 1 || n > 365) return 'Enter 1 to 365 days';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String?>(
                    initialValue: _tankId != null && tanks.any((t) => t.id == _tankId) ? _tankId : null,
                    decoration: const InputDecoration(labelText: 'Linked tank (optional)', prefixIcon: Icon(Icons.water_drop_outlined)),
                    items: [
                      const DropdownMenuItem<String?>(value: null, child: Text('All tanks')),
                      ...tanks.map((t) => DropdownMenuItem<String?>(value: t.id, child: Text(t.name))),
                    ],
                    onChanged: (value) => setState(() => _tankId = value),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reminder enabled'),
                    subtitle: const Text('Show a reminder on the dashboard when due'),
                    value: _reminderEnabled,
                    onChanged: (v) => setState(() => _reminderEnabled = v),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_saving ? 'Saving...' : (editing ? 'Save changes' : 'Save task')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
