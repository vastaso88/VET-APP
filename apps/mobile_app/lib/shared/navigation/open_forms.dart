import 'package:flutter/widgets.dart';

/// The forms the owner is filling in right now. A question the app asks on its
/// own ("Fatto?") waits until there is none (collaudo giro 54).
class OpenForms extends ChangeNotifier {
  OpenForms._();

  static final OpenForms instance = OpenForms._();

  int _open = 0;

  bool get any => _open > 0;

  void opened() => _open++;

  /// Tells the listeners when the last one closes.
  void closed() {
    _open--;
    if (_open == 0) notifyListeners();
  }
}

/// For the state of a page or sheet that is a form: counted in [OpenForms] from
/// when it opens to when it is gone.
mixin OpenFormState<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    OpenForms.instance.opened();
  }

  @override
  void dispose() {
    OpenForms.instance.closed();
    super.dispose();
  }
}
