import 'package:flutter/widgets.dart';

import 'app_controller.dart';

/// Disponibiliza o [AppController] a toda a árvore de widgets e reconstrói
/// os widgets dependentes quando o estado muda.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({super.key, required AppController controller, required super.child})
      : super(notifier: controller);

  /// Obtém o controller e regista dependência (o widget reconstrói-se).
  static AppController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Obtém o controller sem registar dependência (para callbacks).
  static AppController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
