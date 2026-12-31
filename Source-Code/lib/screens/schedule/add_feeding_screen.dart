import 'package:material_ui/material_ui.dart';

import '../../models/feeding_task.dart';
import '../../services/storage/feeding_store.dart';
import '../../utils/validators.dart';

class AddFeedingScreen extends StatefulWidget {
  const AddFeedingScreen({super.key});

  @override
  State<AddFeedingScreen> createState() => _AddFeedingScreenState();
}

class _AddFeedingScreenState extends State<AddFeedingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController(text: 'Feeding');
  final _foodController = TextEditingController(text: 'Flakes');
  final _amountController = TextEditingController();
  late DateTime _scheduledAt = DateTime.now().add(const Duration(hours: 1));
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _foodController.dispose();
    _amountController.dispose();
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
      initialDate: _scheduledAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _scheduledAt = DateTime(picked.year, picked.month, picked.day, _scheduledAt.hour, _scheduledAt.minute);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_scheduledAt));
    if (picked == null || !mounted) return;
    setState(() {
      _scheduledAt = DateTime(_scheduledAt.year, _scheduledAt.month, _scheduledAt.day, picked.hour, picked.minute);
    });
  }

  void _save() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    setState(() => _saving = true);
    final amount = _amountController.text.trim();
    FeedingStore.instance.add(
      FeedingTask(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        food: _foodController.text.trim(),
        amount: amount.isEmpty ? null : amount,
        scheduledAt: _scheduledAt,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feeding time added')));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Add feeding time')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Text('Schedule a feeding', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('Set the meal time, food, and amount to keep fish on a steady routine.',
                      style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Feeding date & time', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(_formatDate(_scheduledAt), style: text.bodyLarge),
                              TextButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today_outlined), label: const Text('Date')),
                              TextButton.icon(onPressed: _pickTime, icon: const Icon(Icons.schedule_outlined), label: const Text('Time')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Meal name',
                      hintText: 'e.g. Morning feeding',
                      prefixIcon: Icon(Icons.restaurant_outlined),
                    ),
                    validator: (v) => Validators.requiredText(v, label: 'Meal name'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _foodController,
                    decoration: const InputDecoration(
                      labelText: 'Food type',
                      hintText: 'e.g. Flakes, pellets, frozen',
                      prefixIcon: Icon(Icons.egg_alt_outlined),
                    ),
                    validator: (v) => Validators.requiredText(v, label: 'Food type'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      labelText: 'Amount (optional)',
                      hintText: 'e.g. 1 pinch',
                      prefixIcon: Icon(Icons.scale_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(_saving ? 'Saving...' : 'Save feeding time'),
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
