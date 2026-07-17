import 'package:fixflow/data/demo_repairs.dart';
import 'package:fixflow/services/quote_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('le devis PDF est généré avec un contenu non vide', () async {
    final bytes = await QuotePdfService.build(demoRepairs().first);

    expect(bytes, isNotEmpty);
    expect(bytes.length, greaterThan(1000));
  });
}
