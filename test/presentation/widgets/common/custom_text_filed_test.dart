import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lala/presentation/widgets/common/custom_text_filed.dart';

void main() {
  testWidgets('shows validation feedback below the shadowed field', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: CustomTextField(
              controller: controller,
              hintText: 'E-posta',
              validator: (value) =>
                  value == null || value.isEmpty ? 'E-posta zorunludur' : null,
            ),
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();

    expect(find.text('E-posta zorunludur'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
  });
}
