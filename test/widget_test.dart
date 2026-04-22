import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:feature_guide_usage_demo/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('首次进入会展示新功能引导并可关闭', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('新功能引导（锚点）'), findsOneWidget);
    expect(find.text('快捷反馈（新）'), findsOneWidget);
    expect(find.text('新增：快捷反馈入口'), findsOneWidget);
    expect(find.text('知道了'), findsOneWidget);

    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();

    expect(find.text('引导已关闭，本版本不再展示'), findsOneWidget);
    expect(find.text('新增：快捷反馈入口'), findsNothing);
  });
}
