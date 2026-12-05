import 'package:frontal/routing/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

extension FrontalNavigation on BuildContext {
  void openModelInstall() {
    push<void>(AppRoutes.modelInstall);
  }

  void leaveModelInstall() {
    if (canPop()) {
      pop();
      return;
    }
    go(AppRoutes.chat);
  }
}
