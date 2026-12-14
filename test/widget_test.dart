import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vacibulero/main.dart';
import 'package:vacibulero/viewmodels/words_viewmodel.dart';

void main() {
  testWidgets('Vacibulero app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WordsViewModel(),
        child: const VacibuleroApp(),
      ),
    );
    expect(find.text('Vacibulero'), findsNothing);
  });
}
