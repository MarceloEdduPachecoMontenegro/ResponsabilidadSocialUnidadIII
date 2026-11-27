import 'package:flutter_test/flutter_test.dart';
import 'package:manos_seguras/main.dart';

void main() {
  testWidgets('ManosSegurasApp renderiza barra superior y navegación principal',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ManosSegurasApp());

    expect(find.text('ManosSeguras • ODS 3'), findsOneWidget);
    expect(find.text('Cumplimiento'), findsOneWidget);
    expect(find.text('Auditar 5M'), findsOneWidget);
    expect(find.text('Servicio UPSS'), findsOneWidget);
  });
}