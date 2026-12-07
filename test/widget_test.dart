
import 'package:flutter_test/flutter_test.dart';
import 'package:uas_mobile_2405007/main.dart';

void main() {
  testWidgets('Menampilkan halaman login Jelajah Nusantara',
      (WidgetTester tester) async {
    await tester.pumpWidget(const WisataApp());

    expect(find.text('Jelajah Nusantara'), findsOneWidget);
    expect(find.text('MASUK'), findsOneWidget);
  });
}
