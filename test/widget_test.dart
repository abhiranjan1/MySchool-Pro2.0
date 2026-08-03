import 'package:edu_connect/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('EduConnect app boots to splash', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: EduConnectApp()),
    );
    await tester.pump();
    expect(find.text('EduConnect'), findsWidgets);
  });
}
