
import 'package:flutter_test/flutter_test.dart';
import 'package:watchlist_app/main.dart';
import 'package:watchlist_app/screens/role_selection_screen.dart';

void main() {
  testWidgets('Halaman pemilihan role tampil', (WidgetTester tester) async {
    await tester.pumpWidget(const WatchlistApp());

    expect(find.byType(RoleSelectionScreen), findsOneWidget);
  });
}
