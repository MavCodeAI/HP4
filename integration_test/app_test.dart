// Integration Tests for HisaabPlus App
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hisaab_plus/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('HisaabPlus End-to-End Tests', () {
    testWidgets('complete user journey: signup -> dashboard -> create invoice -> logout', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Step 1: Navigate to signup
      expect(find.text('HisaabPlus'), findsOneWidget);
      await tester.tap(find.text('Don\'t have an account? Sign Up'));
      await tester.pumpAndSettle();

      // Step 2: Complete signup form
      expect(find.text('Create Account'), findsOneWidget);
      
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name').first,
        'Test Business Owner',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email').first,
        'test@businessowner.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password').first,
        'TestPassword123',
      );
      
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Step 3: Verify dashboard access
      expect(find.text('Enhanced Dashboard'), findsOneWidget);
      expect(find.text('Total Revenue'), findsOneWidget);
      expect(find.text('Total Expenses'), findsOneWidget);
      expect(find.text('Net Profit'), findsOneWidget);

      // Step 4: Navigate to invoice creation
      await tester.tap(find.text('Invoice'));
      await tester.pumpAndSettle();
      
      // Check if we're on invoice screen
      expect(find.text('Advanced Invoice'), findsOneWidget);
      
      // Find and tap the add invoice button
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // Step 5: Fill invoice form
      expect(find.text('Create Invoice'), findsOneWidget);
      
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Customer Name').first,
        'Test Customer ABC',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone Number').first,
        '03001234567',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email').first,
        'customer@testcompany.com',
      );

      // Add an invoice item
      await tester.tap(find.text('Add Item'));
      await tester.pumpAndSettle();
      
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Product Name').first,
        'Test Product',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Quantity').first,
        '2',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Rate').first,
        '1500',
      );
      
      await tester.tap(find.text('Add to Invoice'));
      await tester.pumpAndSettle();

      // Step 6: Save invoice
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Invoice'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify invoice creation success
      expect(find.text('Invoice created successfully'), findsOneWidget);

      // Step 7: Check reports section
      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      
      expect(find.text('Reports & Analytics'), findsOneWidget);
      expect(find.text('Sales'), findsOneWidget);
      expect(find.text('Expenses'), findsOneWidget);

      // Step 8: Navigate to inventory
      await tester.tap(find.text('Inventory'));
      await tester.pumpAndSettle();
      
      expect(find.text('Inventory Management'), findsOneWidget);

      // Step 9: Access settings
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      
      expect(find.text('Advanced Settings'), findsOneWidget);

      // Step 10: Open drawer and logout
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();
      
      // Confirm logout
      await tester.tap(find.widgetWithText(TextButton, 'Logout'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Step 11: Verify back to login screen
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('HisaabPlus'), findsOneWidget);
    });

    testWidgets('customer management flow', (WidgetTester tester) async {
      // Start app and login
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Quick login (assuming account exists from previous test)
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email').first,
        'test@businessowner.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password').first,
        'TestPassword123',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Navigate to customers via drawer
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Customers'));
      await tester.pumpAndSettle();

      // Add new customer
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Customer Name').first,
        'Ahmed Ali Traders',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone').first,
        '03009876543',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email').first,
        'ahmed@alitraders.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Address').first,
        'Shop 123, Main Market, Lahore',
      );
      
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save Customer'));
      await tester.pumpAndSettle();

      // Verify customer was added
      expect(find.text('Ahmed Ali Traders'), findsOneWidget);
    });

    testWidgets('inventory management flow', (WidgetTester tester) async {
      // Start app and navigate to inventory
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Login
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email').first,
        'test@businessowner.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password').first,
        'TestPassword123',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Go to inventory
      await tester.tap(find.text('Inventory'));
      await tester.pumpAndSettle();

      // Add new product
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Product Name').first,
        'Wireless Bluetooth Headphones',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description').first,
        'High-quality wireless headphones with noise cancellation',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Category').first,
        'Electronics',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Purchase Price').first,
        '2500',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Selling Price').first,
        '3500',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Stock Quantity').first,
        '50',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Minimum Stock Level').first,
        '10',
      );
      
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save Product'));
      await tester.pumpAndSettle();

      // Verify product was added
      expect(find.text('Wireless Bluetooth Headphones'), findsOneWidget);
      expect(find.text('Rs. 3,500'), findsOneWidget); // Selling price
    });

    testWidgets('expense tracking flow', (WidgetTester tester) async {
      // Start app and login
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email').first,
        'test@businessowner.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password').first,
        'TestPassword123',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Navigate to expenses via drawer
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Expenses'));
      await tester.pumpAndSettle();

      // Add new expense
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description').first,
        'Office Rent - December 2024',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount').first,
        '45000',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Category').first,
        'Rent',
      );
      
      await tester.tap(find.widgetWithText(ElevatedButton, 'Save Expense'));
      await tester.pumpAndSettle();

      // Verify expense was added
      expect(find.text('Office Rent - December 2024'), findsOneWidget);
      expect(find.text('Rs. 45,000'), findsOneWidget);
    });

    testWidgets('backup and restore flow', (WidgetTester tester) async {
      // Start app and login
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email').first,
        'test@businessowner.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password').first,
        'TestPassword123',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Navigate to settings
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      
      // Go to backup & restore
      await tester.tap(find.text('Backup & Restore'));
      await tester.pumpAndSettle();

      // Create backup
      await tester.tap(find.text('Create Backup'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Verify backup creation
      expect(find.text('Backup created successfully'), findsOneWidget);
    });

    testWidgets('search and filter functionality', (WidgetTester tester) async {
      // Start app and login
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email').first,
        'test@businessowner.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password').first,
        'TestPassword123',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Go to invoices
      await tester.tap(find.text('Invoice'));
      await tester.pumpAndSettle();
      
      // Test search functionality
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      
      await tester.enterText(
        find.widgetWithText(TextField, 'Search invoices...').first,
        'Test Customer',
      );
      await tester.pumpAndSettle();

      // Verify search results
      expect(find.text('Test Customer ABC'), findsAtLeastNWidgets(1));
    });
  });
}
