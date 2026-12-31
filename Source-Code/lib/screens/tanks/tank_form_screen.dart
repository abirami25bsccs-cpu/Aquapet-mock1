import 'package:material_ui/material_ui.dart';

import '../../models/tank.dart';
import '../../services/storage/tank_store.dart';
import '../../utils/validators.dart';

class TankFormScreen extends StatefulWidget {
  const TankFormScreen({super.key, this.tank});

  final Tank? tank;

  @override
  State<TankFormScreen> createState() => _TankFormScreenState();
}

class _TankFormScreenState extends State<TankFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _volumeController;
  late final TextEditingController _notesController;
  late String _type;
  DateTime? _startDate;
  bool _saving = false;

  static const _types = ['freshwater', 'planted', 'saltwater', 'brackish'];

  String _typeLabel(String type) => type.isEmpty ? type : '${type[0].toUpperCase()}${type.substring(1)}';

  @override
  void initState() {
    super.initState();
    final tank = widget.tank;
    _nameController = TextEditingController(text: tank?.name ?? '');
    _volumeController = TextEditingController(text: tank == null ? '' : tank.volumeLiters.toStringAsFixed(0));
    _notesController = TextEditingController(text: tank?.notes ?? '');
    _type = _types.contains(tank?.type) ? tank!.type : 'freshwater';
    _startDate = tank?.startDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _volumeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null || !mounted) return;
    setState(() => _startDate = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final notes = _notesController.text.trim();
    final volume = double.parse(_volumeController.text.trim());
    final store = TankStore.instance;
    if (widget.tank == null) {
      await store.add(
        Tank(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: _nameController.text.trim(),
          type: _type,
          volumeLiters: volume,
          startDate: _startDate,
          notes: notes.isEmpty ? null : notes,
        ),
      );
    } else {
      await store.update(
        widget.tank!.copyWith(
          name: _nameController.text.trim(),
          type: _type,
          volumeLiters: volume,
          startDate: _startDate,
          notes: notes,
        ),
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.tank == null ? 'Tank added' : 'Tank updated')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final editing = widget.tank != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit tank' : 'Add tank')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Text(editing ? 'Update tank details' : 'Create a tank', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('Track water quality, care tasks, and livestock for each aquarium.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Tank name', hintText: 'e.g. Living Room Reef', prefixIcon: Icon(Icons.water_drop_outlined)),
                    validator: (v) => Validators.requiredText(v, label: 'Tank name'),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _type,
                    decoration: const InputDecoration(labelText: 'Tank type', prefixIcon: Icon(Icons.category_outlined)),
                    items: _types.map((t) => DropdownMenuItem(value: t, child: Text(_typeLabel(t)))).toList(),
                    onChanged: (value) => setState(() => _type = value ?? 'freshwater'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _volumeController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Volume (liters)', hintText: 'e.g. 120', prefixIcon: Icon(Icons.straighten), suffixText: 'L'),
                    validator: (v) => Validators.numberInRange(v, min: 1, max: 10000, label: 'Volume'),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.event_outlined),
                      title: const Text('Start date'),
                      subtitle: Text(_startDate == null
                          ? 'Not set'
                          : '${_startDate!.year}-${_startDate!.month.toString().padLeft(2, '0')}-${_startDate!.day.toString().padLeft(2, '0')}'),
                      trailing: TextButton(onPressed: _pickDate, child: const Text('Pick')),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Notes (optional)', hintText: 'Equipment, setup details...', prefixIcon: Icon(Icons.notes_outlined)),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_saving ? 'Saving...' : (editing ? 'Save changes' : 'Add tank')),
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
