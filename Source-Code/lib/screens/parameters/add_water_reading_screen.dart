import 'package:material_ui/material_ui.dart';

import '../../models/parameter_log.dart';
import '../../services/storage/reading_store.dart';
import '../../utils/validators.dart';

class AddWaterReadingScreen extends StatefulWidget {
  const AddWaterReadingScreen({super.key});

  @override
  State<AddWaterReadingScreen> createState() => _AddWaterReadingScreenState();
}

class _AddWaterReadingScreenState extends State<AddWaterReadingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phController = TextEditingController();
  final _ammoniaController = TextEditingController();
  final _tempController = TextEditingController();
  DateTime _loggedAt = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _phController.dispose();
    _ammoniaController.dispose();
    _tempController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _loggedAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _loggedAt = DateTime(picked.year, picked.month, picked.day, _loggedAt.hour, _loggedAt.minute);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_loggedAt));
    if (picked == null || !mounted) return;
    setState(() {
      _loggedAt = DateTime(_loggedAt.year, _loggedAt.month, _loggedAt.day, picked.hour, picked.minute);
    });
  }

  String _formatDate(DateTime dt) {
    final date = '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    final time = TimeOfDay.fromDateTime(dt).format(context);
    return '$date  $time';
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    setState(() => _saving = true);
    final log = ParameterLog(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      tankId: 'demo-tank',
      loggedAt: _loggedAt,
      ph: double.parse(_phController.text.trim()),
      ammoniaPpm: double.parse(_ammoniaController.text.trim()),
      temperatureC: double.parse(_tempController.text.trim()),
    );
    ReadingStore.instance.add(log);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Water reading saved')));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Add water reading')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Text('Log water parameters', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('Enter the latest test results to track aquarium health.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Date & time', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(_formatDate(_loggedAt), style: text.bodyLarge),
                              TextButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today_outlined), label: const Text('Date')),
                              TextButton.icon(onPressed: _pickTime, icon: const Icon(Icons.schedule_outlined), label: const Text('Time')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _NumberField(
                    controller: _phController,
                    label: 'pH',
                    unit: 'pH',
                    hint: 'e.g. 7.2',
                    icon: Icons.science_outlined,
                    validator: (v) => Validators.numberInRange(v, min: 0, max: 14, label: 'pH'),
                  ),
                  const SizedBox(height: 14),
                  _NumberField(
                    controller: _ammoniaController,
                    label: 'Ammonia',
                    unit: 'ppm',
                    hint: 'e.g. 0.0',
                    icon: Icons.bubble_chart_outlined,
                    validator: (v) => Validators.numberInRange(v, min: 0, max: 10, label: 'Ammonia'),
                  ),
                  const SizedBox(height: 14),
                  _NumberField(
                    controller: _tempController,
                    label: 'Temperature',
                    unit: '°C',
                    hint: 'e.g. 26.0',
                    icon: Icons.thermostat_outlined,
                    validator: (v) => Validators.numberInRange(v, min: 0, max: 50, label: 'Temperature'),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_saving ? 'Saving...' : 'Save reading'),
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

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.unit,
    required this.hint,
    required this.icon,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String unit;
  final String hint;
  final IconData icon;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: '$label ($unit)',
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixText: unit,
      ),
      validator: validator,
    );
  }
}
