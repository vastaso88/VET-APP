import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vet_app_mobile/features/pets/presentation/widgets/pet_sections.dart';

void main() {
  testWidgets('a section with short words is as wide as the page', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PetSection(title: 'Nome', children: [Text('Moka')]),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(PetSection)).width, 800);
  });
}
