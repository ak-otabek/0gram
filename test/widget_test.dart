import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:zerogram/main.dart';
import 'package:zerogram/providers/theme_provider.dart';

void main() {
  testWidgets('shows setup screen when Firebase is not configured',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const ZeroGramApp(firebaseError: 'not configured'),
      ),
    );
    expect(find.text('Firebase setup required'), findsOneWidget);
  });
}
