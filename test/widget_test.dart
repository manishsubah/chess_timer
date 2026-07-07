import 'package:chess_timer/app/app.dart';
import 'package:chess_timer/app/constants/app_strings.dart';
import 'package:chess_timer/app/di/injection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();
  });

  testWidgets('App loads timer page', (WidgetTester tester) async {
    await tester.pumpWidget(const ChessTimerApp());
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.playerOneDefault), findsOneWidget);
    expect(find.text(AppStrings.playerTwoDefault), findsOneWidget);
  });
}
