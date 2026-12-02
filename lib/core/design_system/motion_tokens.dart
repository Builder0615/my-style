import 'package:flutter/widgets.dart';

abstract final class MotionTokens {
  static const routeEnterDuration = Duration(milliseconds: 260);
  static const routeExitDuration = Duration(milliseconds: 200);
  static const routeCurve = Curves.fastOutSlowIn;
  static const selectionDuration = Duration(milliseconds: 180);
  static const generationHighlightDuration = Duration(milliseconds: 4200);
  static const generationPercentDuration = Duration(milliseconds: 420);

  static bool shouldReduce(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      WidgetsBinding
          .instance
          .platformDispatcher
          .accessibilityFeatures
          .reduceMotion;
}
