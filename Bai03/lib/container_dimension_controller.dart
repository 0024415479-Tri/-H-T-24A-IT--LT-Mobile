import 'package:material_ui/material_ui.dart';

class ContainerDimensionController extends ChangeNotifier {
  double _radius = 50.0;
  String? _error;

  double get radius => _radius;
  String? get error => _error;

  void updateRadius(String text) {
    final value = double.tryParse(text);
    if (value == null || value < 10 || value > 200) {
      _error = 'Bán kính phải từ 10 đến 200';
    } else {
      _radius = value;
      _error = null;
    }
    notifyListeners();
  }
}
