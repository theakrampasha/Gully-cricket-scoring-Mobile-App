import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gully_cricket_app/main.dart';
import 'package:gully_cricket_app/models/match_models.dart';
import 'package:gully_cricket_app/screens/gully_loading_screen.dart';
import 'package:gully_cricket_app/screens/team_setup_screen.dart';
import 'package:gully_cricket_app/services/cricket_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Gully Cricket App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const GullyCricketApp());
    expect(find.byType(GullyCricketApp), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('TeamSetupScreen 3-step wizard and coin toss test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    bool matchStarted = false;

    await tester.pumpWidget(
      MaterialApp(
        home: TeamSetupScreen(
          onStartMatch: (a, b, ap, bp, ov, tw, td, r) {
            matchStarted = true;
          },
        ),
      ),
    );

    // Initial step 1: Team A
    expect(find.text('Chintu'), findsOneWidget);
    expect(find.text('Bunty'), findsOneWidget);

    // Test Theme toggle button
    final themeToggleBtn = find.byKey(const Key('theme_toggle_button'));
    expect(themeToggleBtn, findsOneWidget);
    await tester.tap(themeToggleBtn);
    await tester.pumpAndSettle();
    // Toggle back to dark
    await tester.tap(themeToggleBtn);
    await tester.pumpAndSettle();

    // 1. Add player 'Raju' to Team A via input
    final inputFinder = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.hintText == 'Enter cricketer name...',
    );
    expect(inputFinder, findsOneWidget);
    await tester.enterText(inputFinder, 'Raju');
    await tester.pump();

    final addBtnFinder = find.widgetWithText(ElevatedButton, 'Add');
    expect(addBtnFinder, findsOneWidget);
    await tester.tap(addBtnFinder);
    await tester.pumpAndSettle();

    expect(find.text('Raju'), findsOneWidget);

    // 2. Add player 'Vicky' via quick suggestion chip
    final vickyChip = find.text('+ Vicky');
    if (vickyChip.evaluate().isNotEmpty) {
      await tester.tap(vickyChip);
      await tester.pumpAndSettle();
      expect(find.text('Vicky'), findsOneWidget);
    }

    // 3. Step 1 -> Step 2: Proceed to Team B
    final nextTeamBBtn = find.widgetWithText(ElevatedButton, 'Next: Configure Team B');
    expect(nextTeamBBtn, findsOneWidget);
    await tester.tap(nextTeamBBtn);
    await tester.pumpAndSettle();

    // Now in Step 2: Team B
    expect(find.text('Step 2: Configure Team B'), findsOneWidget);
    expect(find.text('Galli Blasters'), findsWidgets);

    // 4. Step 2 -> Step 3: Proceed to Coin Toss
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();

    final nextTossBtn = find.widgetWithText(ElevatedButton, 'Next: Go to Coin Toss 🪙');
    expect(nextTossBtn, findsOneWidget);
    await tester.tap(nextTossBtn);
    await tester.pumpAndSettle();

    // Now in Step 3: Coin Toss Page
    expect(find.text('🪙 COIN TOSS (50/50 RANDOM)'), findsOneWidget);

    // Test direct selection of Team B
    final teamBCard = find.byKey(const Key('toss_card_team_b'));
    expect(teamBCard, findsOneWidget);
    await tester.tap(teamBCard);
    await tester.pumpAndSettle();
    expect(find.text('Galli Blasters Won the Toss!'), findsOneWidget);

    // Test direct selection of Team A
    final teamACard = find.byKey(const Key('toss_card_team_a'));
    expect(teamACard, findsOneWidget);
    await tester.tap(teamACard);
    await tester.pumpAndSettle();
    expect(find.text('Mohalla Strikers Won the Toss!'), findsOneWidget);

    // 5. Flip the coin via its dedicated random button!
    final flipRandomBtn = find.byKey(const Key('flip_coin_random_button'));
    expect(flipRandomBtn, findsOneWidget);
    await tester.tap(flipRandomBtn);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    // Or tap the 3D coin directly
    final coinButton = find.byKey(const Key('toss_coin_button'));
    expect(coinButton, findsOneWidget);
    await tester.tap(coinButton);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    // Clear any SnackBar
    ScaffoldMessenger.of(tester.element(find.byType(TeamSetupScreen))).clearSnackBars();
    await tester.pumpAndSettle();

    // Start Match button
    final startMatchBtn = find.byKey(const Key('start_match_button'));
    expect(startMatchBtn, findsOneWidget);
    await tester.ensureVisible(startMatchBtn);
    await tester.tap(startMatchBtn);
    await tester.pumpAndSettle();

    expect(matchStarted, isTrue);
  });

  testWidgets('GullyLoadingScreen interactive animation and completion test', (WidgetTester tester) async {
    bool completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: GullyLoadingScreen(
          duration: const Duration(milliseconds: 2300),
          onAnimationComplete: () => completed = true,
        ),
      ),
    );

    expect(find.byType(GullyLoadingScreen), findsOneWidget);

    // Interactive tap triggers spark effect
    await tester.tapAt(const Offset(200, 300));
    await tester.pump(const Duration(milliseconds: 100));

    // Advance beyond 2300ms
    await tester.pump(const Duration(milliseconds: 2400));
    expect(completed, isTrue);
  });

  testWidgets('GullyLoadingScreen as Welcome Page shows enter button and Akram Pasha branding', (WidgetTester tester) async {
    bool entered = false;
    await tester.pumpWidget(
      MaterialApp(
        home: GullyLoadingScreen(
          isWelcomePage: true,
          duration: const Duration(milliseconds: 1000),
          onAnimationComplete: () => entered = true,
        ),
      ),
    );

    // Verify "Akram Pasha" and "DEVELOPED BY" are displayed prominently
    expect(find.text('Akram Pasha'), findsOneWidget);
    expect(find.text('DEVELOPED BY'), findsOneWidget);
    expect(find.text('Galli Cricket Scoring'), findsOneWidget);

    // Allow post-frame callback to trigger _startAnimation
    await tester.pump();

    // Pump to complete animation
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump();

    // Find and tap the enter button
    final enterBtn = find.byKey(const Key('enter_arena_button'));
    expect(enterBtn, findsOneWidget);
    await tester.tap(enterBtn);
    await tester.pump();

    expect(entered, isTrue);
  });

  testWidgets('Narrow screen responsive test for Top Nav Bar and GullyRulesModal', (WidgetTester tester) async {
    // Standard phone screen 360 x 640 logical pixels
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: TeamSetupScreen(
          onStartMatch: (a, b, ap, bp, ov, tw, td, r) {},
          onShowWelcome: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Top Nav Bar rendered with Home, brand, theme toggle, and rules without overflow
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Galli Cricket'), findsOneWidget);
    expect(find.byKey(const Key('theme_toggle_button')), findsOneWidget);

    // Open Rules modal on narrow screen
    final rulesBtn = find.text('5');
    expect(rulesBtn, findsOneWidget);
    await tester.tap(rulesBtn);
    await tester.pumpAndSettle();

    // Verify modal is open and has App Theme Mode segmented toggle without overflow
    expect(find.text('Strict Gully Rules'), findsOneWidget);
    expect(find.text('App Theme Mode'), findsOneWidget);
    expect(find.text('Dark'), findsWidgets);
    expect(find.text('Light'), findsWidgets);

    // Toggle to Light mode inside modal
    final lightChip = find.text('Light').first;
    await tester.tap(lightChip);
    await tester.pumpAndSettle();

    // Toggle back to Dark mode inside modal
    final darkChip = find.text('Dark').first;
    await tester.tap(darkChip);
    await tester.pumpAndSettle();

    // Close modal
    final saveBtn = find.widgetWithText(ElevatedButton, 'Save & Apply Rules');
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
  });

  test('Cricket match scoring logic test', () async {
    final service = CricketService();
    final match = await service.createMatch(
      teamAName: 'Street Strikers',
      teamBName: 'Galli Blasters',
      teamAPlayers: ['Chintu', 'Bunty', 'Rocky'],
      teamBPlayers: ['Sharma Ji', 'Guddu', 'Pappu'],
      totalOvers: 2,
      tossWinner: 'Street Strikers',
      tossDecision: 'BAT',
      gullyRules: GullyRulesModel(oneTipOneHandAllowed: true),
    );

    expect(match.firstInnings, isNotNull);
    expect(match.firstInnings!.totalRuns, 0);

    // Score a 4
    final m1 = await service.recordBall(match, runsBatter: 4);
    expect(m1.firstInnings!.totalRuns, 4);

    // Score a 1-Tip One-Hand dismissal
    final m2 = await service.recordBall(
      m1,
      runsBatter: 0,
      isWicket: true,
      wicketType: 'ONE_TIP_ONE_HAND',
    );
    expect(m2.firstInnings!.wickets, 1);
  });
}
