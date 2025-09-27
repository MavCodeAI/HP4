// Widget Tests for Login Screen
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:hisaab_plus/screens/auth/login_screen.dart';
import 'package:hisaab_plus/services/auth_service.dart';

void main() {
  group('LoginScreen Widget Tests', () {
    Widget createLoginScreen() {
      return MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => AuthService(),
          child: const LoginScreen(),
        ),
      );
    }

    testWidgets('should display all UI elements correctly', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(createLoginScreen());

      // Assert
      expect(find.text('HisaabPlus'), findsOneWidget);
      expect(find.text('Professional Business Management'), findsOneWidget);
      expect(find.text('Sign In'), findsNWidgets(2)); // Title and button
      expect(find.text('Don\'t have an account? Sign Up'), findsOneWidget);
      
      // Check form fields
      expect(find.byType(TextFormField), findsNWidgets(2)); // Email + Password
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      
      // Check icons
      expect(find.byIcon(Icons.account_balance), findsOneWidget);
      expect(find.byIcon(Icons.email), findsOneWidget);
      expect(find.byIcon(Icons.lock), findsOneWidget);
    });

    testWidgets('should validate email field with invalid input', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createLoginScreen());

      // Act
      await tester.enterText(find.byType(TextFormField).first, 'invalid-email');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pump();

      // Assert
      expect(find.text('Please enter a valid email address'), findsOneWidget);
    });

    testWidgets('should validate password field when empty', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createLoginScreen());

      // Act
      await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pump();

      // Assert
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('should toggle password visibility', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createLoginScreen());
      final passwordField = find.byType(TextFormField).last;
      
      // Initial state - password should be obscured
      TextFormField passwordWidget = tester.widget(passwordField);
      expect(passwordWidget.obscureText, true);

      // Act - tap visibility toggle
      await tester.tap(find.byIcon(Icons.visibility));
      await tester.pump();

      // Assert - password should be visible
      passwordWidget = tester.widget(passwordField);
      expect(passwordWidget.obscureText, false);
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);

      // Act - tap again to hide
      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();

      // Assert - password should be obscured again
      passwordWidget = tester.widget(passwordField);
      expect(passwordWidget.obscureText, true);
      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('should navigate to signup screen when signup link tapped', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => AuthService(),
          child: const LoginScreen(),
        ),
        routes: {
          '/signup': (context) => const Scaffold(
            body: Center(child: Text('Signup Screen')),
          ),
        },
      ));

      // Act
      await tester.tap(find.text('Don\'t have an account? Sign Up'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Signup Screen'), findsOneWidget);
    });

    testWidgets('should show loading state when login button pressed with valid data', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createLoginScreen());

      // Act
      await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'TestPassword123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pump();

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display app logo with correct styling', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(createLoginScreen());

      // Assert
      final logoContainer = find.byType(Container).first;
      expect(logoContainer, findsOneWidget);
      
      final Container containerWidget = tester.widget(logoContainer);
      expect(containerWidget.constraints?.maxWidth, 120);
      expect(containerWidget.constraints?.maxHeight, 120);
    });

    testWidgets('should have proper accessibility labels', (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(createLoginScreen());

      // Assert
      expect(find.bySemanticsLabel('Email'), findsOneWidget);
      expect(find.bySemanticsLabel('Password'), findsOneWidget);
    });

    testWidgets('should maintain form state when keyboard appears', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createLoginScreen());
      const emailText = 'test@example.com';
      const passwordText = 'TestPassword123';

      // Act
      await tester.enterText(find.byType(TextFormField).first, emailText);
      await tester.enterText(find.byType(TextFormField).last, passwordText);
      
      // Simulate keyboard appearance
      tester.binding.window.viewInsetsTestValue = const FakeViewPadding(bottom: 300);
      await tester.pump();

      // Assert
      expect(find.text(emailText), findsOneWidget);
      expect(find.text(passwordText), findsOneWidget);
      
      // Clean up
      tester.binding.window.clearViewInsetsTestValue();
    });
  });
}

// Helper class for testing
class FakeViewPadding implements ViewPadding {
  const FakeViewPadding({required this.bottom});
  
  final double bottom;
  
  @override
  double get left => 0.0;
  
  @override
  double get top => 0.0;
  
  @override
  double get right => 0.0;
}
