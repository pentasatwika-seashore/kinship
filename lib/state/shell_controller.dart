import 'package:flutter/foundation.dart';

/// Bottom-navigation tabs.
enum ShellTab { shop, cart, orders }

/// Lets any screen switch the bottom tab — e.g. "View my orders" on the success
/// screen. Tiny, but it keeps the navigation out of the widgets' constructor
/// parameters.
class ShellController extends ChangeNotifier {
  ShellController._();

  static final ShellController instance = ShellController._();

  ShellTab _tab = ShellTab.shop;
  ShellTab get tab => _tab;

  void open(ShellTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }
}
