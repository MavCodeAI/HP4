// Unit Tests for AuthService
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab_plus/services/auth_service.dart';
import 'package:hisaab_plus/models/user_models.dart';

void main() {
  group('AuthService Tests', () {
    late AuthService authService;

    setUp(() {
      authService = AuthService();
    });

    tearDown(() {
      // Clean up after each test
    });

    group('User Registration', () {
      test('should create user account successfully with valid data', () async {
        // Arrange
        const name = 'Test User';
        const email = 'test@example.com';
        const password = 'TestPassword123';

        // Act
        final result = await authService.signUp(name, email, password);

        // Assert
        expect(result, true);
        expect(authService.isAuthenticated, true);
        expect(authService.currentUser?.name, name);
        expect(authService.currentUser?.email, email);
        expect(authService.currentUser?.role, UserRole.owner);
      });

      test('should fail with duplicate email', () async {
        // Arrange
        const name1 = 'Test User 1';
        const name2 = 'Test User 2';
        const email = 'duplicate@example.com';
        const password = 'TestPassword123';

        // Act - Create first user
        await authService.signUp(name1, email, password);
        await authService.logout();

        // Assert - Second user with same email should fail
        expect(
          () => authService.signUp(name2, email, password),
          throwsA(isA<Exception>()),
        );
      });

      test('should hash password securely', () async {
        // Arrange
        const name = 'Test User';
        const email = 'test@example.com';
        const password = 'TestPassword123';

        // Act
        await authService.signUp(name, email, password);

        // Assert
        expect(authService.currentUser?.password, isNot(password));
        expect(authService.currentUser?.password.length, 64); // SHA-256 hash length
      });
    });

    group('User Login', () {
      test('should login successfully with correct credentials', () async {
        // Arrange
        const name = 'Test User';
        const email = 'test@example.com';
        const password = 'TestPassword123';
        
        await authService.signUp(name, email, password);
        await authService.logout();

        // Act
        final result = await authService.login(email, password);

        // Assert
        expect(result, true);
        expect(authService.isAuthenticated, true);
        expect(authService.currentUser?.email, email);
      });

      test('should fail with incorrect password', () async {
        // Arrange
        const name = 'Test User';
        const email = 'test@example.com';
        const password = 'TestPassword123';
        const wrongPassword = 'WrongPassword123';
        
        await authService.signUp(name, email, password);
        await authService.logout();

        // Act & Assert
        expect(
          () => authService.login(email, wrongPassword),
          throwsA(isA<Exception>()),
        );
      });

      test('should fail with non-existent email', () async {
        // Arrange
        const email = 'nonexistent@example.com';
        const password = 'TestPassword123';

        // Act & Assert
        expect(
          () => authService.login(email, password),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('User Logout', () {
      test('should logout successfully', () async {
        // Arrange
        const name = 'Test User';
        const email = 'test@example.com';
        const password = 'TestPassword123';
        
        await authService.signUp(name, email, password);
        expect(authService.isAuthenticated, true);

        // Act
        await authService.logout();

        // Assert
        expect(authService.isAuthenticated, false);
        expect(authService.currentUser, null);
      });
    });

    group('Password Management', () {
      test('should change password successfully', () async {
        // Arrange
        const name = 'Test User';
        const email = 'test@example.com';
        const oldPassword = 'OldPassword123';
        const newPassword = 'NewPassword123';
        
        await authService.signUp(name, email, oldPassword);
        final oldHashedPassword = authService.currentUser?.password;

        // Act
        final result = await authService.changePassword(oldPassword, newPassword);

        // Assert
        expect(result, true);
        expect(authService.currentUser?.password, isNot(oldHashedPassword));
      });

      test('should fail to change password with wrong current password', () async {
        // Arrange
        const name = 'Test User';
        const email = 'test@example.com';
        const password = 'TestPassword123';
        const wrongCurrentPassword = 'WrongPassword123';
        const newPassword = 'NewPassword123';
        
        await authService.signUp(name, email, password);

        // Act & Assert
        expect(
          () => authService.changePassword(wrongCurrentPassword, newPassword),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('Profile Management', () {
      test('should update user profile successfully', () async {
        // Arrange
        const name = 'Test User';
        const email = 'test@example.com';
        const password = 'TestPassword123';
        const newName = 'Updated Test User';
        
        await authService.signUp(name, email, password);

        // Act
        final result = await authService.updateProfile(newName);

        // Assert
        expect(result, true);
        expect(authService.currentUser?.name, newName);
      });
    });

    group('Email Validation', () {
      test('should check if email exists', () async {
        // Arrange
        const name = 'Test User';
        const email = 'test@example.com';
        const password = 'TestPassword123';
        
        await authService.signUp(name, email, password);

        // Act
        final exists = await authService.emailExists(email);
        final notExists = await authService.emailExists('nonexistent@example.com');

        // Assert
        expect(exists, true);
        expect(notExists, false);
      });
    });
  });
}
