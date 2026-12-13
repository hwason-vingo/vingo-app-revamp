import 'package:flutter/widgets.dart';

import '../../app/types.dart';
import '../../components/components.dart';
import 'area.dart';
import 'intent_interests.dart';
import 'login.dart';
import 'practice_won.dart';
import 'welcome.dart';

/// Figma page "Onboarding" (2:8): the 7-step flow + the alternate "C" design (4 screens).
ScreenDef _a(String id, String title, String frame, String node, WidgetBuilderFn b) => ScreenDef(
      id: id,
      title: title,
      group: 'Onboarding',
      kind: ScreenKind.onboarding,
      statusBar: StatusBarStyle.dark,
      figmaFrame: frame,
      figmaNodeId: node,
      builder: (_) => b(),
    );

ScreenDef _c(String id, String title, String frame, String node, WidgetBuilderFn b) => ScreenDef(
      id: id,
      title: title,
      group: 'Onboarding · variant C',
      kind: ScreenKind.onboarding,
      statusBar: StatusBarStyle.dark,
      figmaFrame: frame,
      figmaNodeId: node,
      builder: (_) => b(),
    );

typedef WidgetBuilderFn = Widget Function();

final List<ScreenDef> screens = [
  _a(S.welcome, 'Welcome', '01 Welcome', '13:2', () => const WelcomeScreen()),
  _a(S.login, 'Log in', '02 Log in', '13:60', () => const LoginScreen()),
  _a(S.intent, 'What brings you here', '03 What brings you here', '13:107', () => const IntentScreen()),
  _a(S.interests, 'Pick interests', '04 Pick interests', '13:156', () => const InterestsScreen()),
  _a(S.area, 'Your area', '05 Your area', '13:231', () => const AreaScreen()),
  _a(S.practice, 'Practice auction', '06 Practice auction', '13:280', () => const PracticeScreen()),
  _a(S.wonCredit, 'You won', '07 You won', '13:348', () => const WonCreditScreen()),
  _c(S.welcomeC, 'C · Welcome', 'C · 01 Welcome', '72:1892', () => const WelcomeScreenC()),
  _c(S.loginC, 'C · Log in', 'C · 02 Log in', '41:178', () => const LoginScreen(variantC: true)),
  _c(S.interestsC, 'C · Pick interests', 'C · 03 Pick interests', '41:180', () => const InterestsScreenC()),
  _c(S.areaC, 'C · Your area', 'C · 04 Your area', '41:182', () => const AreaScreenC()),
];
