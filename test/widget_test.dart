
import 'package:flutter_test/flutter_test.dart';
import 'package:watchlist_app/main.dart';

void main() {
  testWidgets('WATCHLIST tampil', (WidgetTester tester) async {
    await tester.pumpWidget(const WatchlistApp());

    expect(find.text('WATCHLIST'), findsOneWidget);
  });
}
