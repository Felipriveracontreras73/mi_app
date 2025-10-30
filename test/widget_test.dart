
/*
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_app/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the home screen loads with expected elements
    expect(find.text('Sistema de Gestión'), findsOneWidget);
    expect(find.text('Ventas'), findsOneWidget);
    expect(find.text('Inventario'), findsOneWidget);
    expect(find.text('Reportes'), findsOneWidget);
  });

  testWidgets('Navigation to Sales screen works', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    
    // Tap the Sales button
    await tester.tap(find.text('Ventas'));
    await tester.pumpAndSettle(); // Wait for navigation animation
    
    // Verify we're on the Sales screen
    expect(find.text('Ventas'), findsOneWidget); // AppBar title
    expect(find.text('Cultivo'), findsOneWidget); // TextField label
  });
}
*/