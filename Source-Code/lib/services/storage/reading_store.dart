import 'package:material_ui/material_ui.dart';

import '../../models/parameter_log.dart';

class ReadingStore extends ChangeNotifier {
  ReadingStore._();
  static final ReadingStore instance = ReadingStore._();

  final List<ParameterLog> _readings = [];

  List<ParameterLog> get readings => List.unmodifiable(_readings);

  ParameterLog? get latest => _readings.isEmpty ? null : _readings.first;

  void add(ParameterLog log) {
    _readings.insert(0, log);
    notifyListeners();
  }
}
