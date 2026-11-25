import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:posewear/core/design_system/posewear_app_bar.dart';
import 'package:posewear/core/design_system/posewear_icons.dart';
import 'package:posewear/core/design_system/posewear_search_field.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('keeps search input centered while typing and clearing', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = TextEditingController();
    final focusNode = FocusNode();
    final searchText = ''.obs;
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: TThemeBuilder.light(TThemeData.defaultData()),
        home: Scaffold(
          appBar: PoseWearAppBar(
            onBack: () {},
            centerTitle: false,
            title: PoseWearSearchField(
              controller: controller,
              focusNode: focusNode,
              heroTag: 'test-search-field',
              hintText: 'Search',
              suffix: Obx(
                () => searchText.value.isEmpty
                    ? const SizedBox.shrink()
                    : PoseWearIconButton(
                        asset: Assets.icons.close,
                        semanticLabel: 'Clear search',
                        onPressed: () {
                          controller.clear();
                          searchText.value = '';
                        },
                      ),
              ),
              onChanged: (value) => searchText.value = value,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final shellFinder = find.byKey(
      const ValueKey('posewear-search-field-shell'),
    );
    final editorFinder = find.byType(EditableText);
    expect(tester.getRect(shellFinder).height, 48);
    expect(tester.takeException(), isNull);

    await tester.enterText(editorFinder, 'portrait search');
    await tester.pumpAndSettle();
    expect(controller.text, 'portrait search');
    expect(searchText.value, 'portrait search');
    expect(find.bySemanticsLabel('Clear search'), findsOneWidget);

    final editableState = tester.state<EditableTextState>(editorFinder);
    final caret = editableState.renderEditable.getLocalRectForCaret(
      TextPosition(offset: controller.selection.extentOffset),
    );
    final caretCenter = editableState.renderEditable.localToGlobal(
      caret.center,
    );
    final shellCenter = tester.getRect(shellFinder).center;
    expect((shellCenter.dy - caretCenter.dy).abs(), lessThan(3));
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is PoseWearIconButton && widget.asset == Assets.icons.close,
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.text, isEmpty);
    expect(searchText.value, isEmpty);
    expect(find.bySemanticsLabel('Clear search'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
