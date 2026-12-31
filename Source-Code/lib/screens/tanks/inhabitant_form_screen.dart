import 'package:material_ui/material_ui.dart';

import '../../models/inhabitant.dart';
import '../../services/storage/inhabitant_store.dart';
import '../../services/storage/tank_store.dart';
import '../../utils/fish_compatibility.dart';
import '../../utils/validators.dart';

class InhabitantFormScreen extends StatefulWidget {
  const InhabitantFormScreen({super.key, required this.tankId, this.inhabitant});

  final String tankId;
  final Inhabitant? inhabitant;

  @override
  State<InhabitantFormScreen> createState() => _InhabitantFormScreenState();
}

class _InhabitantFormScreenState extends State<InhabitantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _notesController;
  late String _speciesType;
  bool _saving = false;

  static const _types = ['fish', 'invertebrate', 'plant'];

  @override
  void initState() {
    super.initState();
    final item = widget.inhabitant;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(text: (item?.quantity ?? 1).toString());
    _notesController = TextEditingController(text: item?.notes ?? '');
    _speciesType = _types.contains(item?.speciesType) ? item!.speciesType : 'fish';
    _nameController.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Widget? _buildCompatibilityPreview() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return null;
    final tank = TankStore.instance.byId(widget.tankId);
    if (tank == null) return null;
    final others = InhabitantStore.instance
        .forTank(widget.tankId)
        .where((i) => i.id != widget.inhabitant?.id)
        .toList();
    final candidate = Inhabitant(
      id: widget.inhabitant?.id ?? 'preview',
      tankId: widget.tankId,
      name: name,
      speciesType: _speciesType,
      quantity: int.tryParse(_quantityController.text.trim()) ?? 1,
    );
    final result = FishCompatibilityService.check(tank: tank, inhabitants: [...others, candidate]);
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final level = result.level == CompatibilityLevel.unknown ? CompatibilityLevel.warning : result.level;
    final (label, color, icon) = switch (level) {
      CompatibilityLevel.compatible => ('Compatible', colors.primary, Icons.check_circle_outline),
      CompatibilityLevel.warning => ('Warning', colors.tertiary, Icons.warning_amber_rounded),
      CompatibilityLevel.conflict => ('Conflict', colors.error, Icons.error_outline),
      CompatibilityLevel.unknown => ('Check manually', colors.outline, Icons.help_outline),
    };
    final messages = <String>[
      for (final issue in result.issues.take(3)) issue.message,
      if (result.unknownNames.isNotEmpty)
        '${result.unknownNames.join(', ')} is not in the built-in list. Check compatibility before adding.',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.balance_outlined, size: 20, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Compatibility check', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                ),
                Chip(
                  avatar: Icon(icon, size: 18, color: color),
                  label: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            if (messages.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'This species can live with the current inhabitants in this tank.',
                  style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                ),
              )
            else
              for (final message in messages)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(message, style: text.bodySmall),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final notes = _notesController.text.trim();
    final qty = int.parse(_quantityController.text.trim());
    final store = InhabitantStore.instance;
    if (widget.inhabitant == null) {
      await store.add(
        Inhabitant(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          tankId: widget.tankId,
          name: _nameController.text.trim(),
          speciesType: _speciesType,
          quantity: qty,
          addedDate: DateTime.now(),
          notes: notes.isEmpty ? null : notes,
        ),
      );
    } else {
      await store.update(
        widget.inhabitant!.copyWith(
          name: _nameController.text.trim(),
          speciesType: _speciesType,
          quantity: qty,
          notes: notes,
        ),
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.inhabitant == null ? 'Inhabitant added' : 'Inhabitant updated')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final editing = widget.inhabitant != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit inhabitant' : 'Add inhabitant')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Text(editing ? 'Update livestock or plant' : 'Add livestock or plant', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('Keep a simple inventory of fish, invertebrates, and plants.', style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g. Neon Tetra', prefixIcon: Icon(Icons.pets_outlined)),
                    validator: (v) => Validators.requiredText(v, label: 'Name'),
                  ),
                  if (_buildCompatibilityPreview() case final preview?) ...[
                    const SizedBox(height: 10),
                    preview,
                  ],
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _speciesType,
                    decoration: const InputDecoration(labelText: 'Species type', prefixIcon: Icon(Icons.category_outlined)),
                    items: _types.map((t) => DropdownMenuItem(value: t, child: Text('${t[0].toUpperCase()}${t.substring(1)}'))).toList(),
                    onChanged: (value) => setState(() => _speciesType = value ?? 'fish'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Quantity', hintText: 'e.g. 6', prefixIcon: Icon(Icons.numbers)),
                    validator: (v) => Validators.numberInRange(v, min: 1, max: 10000, label: 'Quantity'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Notes (optional)', prefixIcon: Icon(Icons.notes_outlined)),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_saving ? 'Saving...' : (editing ? 'Save changes' : 'Add inhabitant')),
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
