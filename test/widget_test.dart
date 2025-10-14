import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openstreetmap/main.dart';

void main() {
  testWidgets('Map app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the map screen is loaded
    expect(find.text('Navigation avec OpenStreetMap'), findsOneWidget);

    // Verify that the loading indicator is shown initially
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Obtention de votre position...'), findsOneWidget);

    // Verify that the floating action button is present
    expect(find.byIcon(Icons.my_location), findsOneWidget);
  });

  testWidgets('App bar test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Verify app bar elements
    expect(find.text('Navigation avec OpenStreetMap'), findsOneWidget);
    
    // Le bouton clear n'apparaît que quand il y a une route
    // donc on ne le teste pas dans l'état initial
  });

  testWidgets('Location permission handling', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Attendre que les widgets se chargent
    await tester.pump(const Duration(seconds: 1));

    // Vérifier que l'interface gère correctement l'attente de localisation
    expect(find.byType(CircularProgressIndicator), findsWidgets);
  });

  testWidgets('Floating action buttons test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Vérifier que le bouton de localisation est présent
    expect(find.byIcon(Icons.my_location), findsOneWidget);
    
    // Taper sur le bouton de localisation
    await tester.tap(find.byIcon(Icons.my_location));
    await tester.pump();
    
    // Le bouton devrait toujours être là après le tap
    expect(find.byIcon(Icons.my_location), findsOneWidget);
  });
}