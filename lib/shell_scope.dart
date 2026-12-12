/// Lets a screen ask the shell to switch tab.
library;

import 'package:material_ui/material_ui.dart';

class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.selectTab, required super.child});

  final ValueChanged<int> selectTab;

  static ShellScope of(BuildContext context) {
    final ShellScope? scope = context.dependOnInheritedWidgetOfExactType<ShellScope>();
    assert(scope != null, 'ShellScope missing');
    return scope!;
  }

  @override
  bool updateShouldNotify(ShellScope oldWidget) => oldWidget.selectTab != selectTab;
}
