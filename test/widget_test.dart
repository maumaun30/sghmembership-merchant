import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sghmembership_merchant/main.dart';

void main() {
  testWidgets('MerchantApp boots without throwing', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MerchantApp()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
