// Test Helpers and Mocks
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab_plus/services/auth_service.dart';
import 'package:hisaab_plus/services/financial_service.dart';
import 'package:hisaab_plus/models/user_models.dart';
import 'package:hisaab_plus/models/financial_models.dart';

class MockAuthService extends AuthService {
  bool _isAuthenticated = false;
  User? _currentUser;

  @override
  bool get isAuthenticated => _isAuthenticated;

  @override
  User? get currentUser => _currentUser;

  @override
  Future<bool> signUp(String name, String email, String password) async {
    // Simulate signup delay
    await Future.delayed(const Duration(milliseconds: 100));
    
    _currentUser = User(
      id: '1',
      name: name,
      email: email,
      password: 'hashed_password',
      role: UserRole.owner,
      createdAt: DateTime.now(),
    );
    _isAuthenticated = true;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 100));
    
    if (email == 'test@example.com' && password == 'TestPassword123') {
      _currentUser = User(
        id: '1',
        name: 'Test User',
        email: email,
        password: 'hashed_password',
        role: UserRole.owner,
        createdAt: DateTime.now(),
      );
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    throw Exception('Invalid credentials');
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  // Helper method for testing
  void setMockUser(User user) {
    _currentUser = user;
    _isAuthenticated = true;
    notifyListeners();
  }
}

class MockFinancialService extends FinancialService {
  final List<CreditDebitAccount> _mockAccounts = [];
  final List<Expense> _mockExpenses = [];

  @override
  List<CreditDebitAccount> get accounts => _mockAccounts;

  @override
  List<Expense> get expenses => _mockExpenses;

  @override
  Future<void> addCreditDebitAccount(CreditDebitAccount account) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _mockAccounts.add(account);
    notifyListeners();
  }

  @override
  Future<void> addExpense(Expense expense) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _mockExpenses.add(expense);
    notifyListeners();
  }

  // Helper methods for testing
  void addMockAccount(CreditDebitAccount account) {
    _mockAccounts.add(account);
    notifyListeners();
  }

  void addMockExpense(Expense expense) {
    _mockExpenses.add(expense);
    notifyListeners();
  }

  void clearMockData() {
    _mockAccounts.clear();
    _mockExpenses.clear();
    notifyListeners();
  }
}

// Test Data Builders
class TestDataBuilder {
  static User createTestUser({
    String id = '1',
    String name = 'Test User',
    String email = 'test@example.com',
    UserRole role = UserRole.owner,
  }) {
    return User(
      id: id,
      name: name,
      email: email,
      password: 'hashed_password',
      role: role,
      createdAt: DateTime.now(),
    );
  }

  static CreditDebitAccount createTestAccount({
    String id = '1',
    String partyName = 'Test Customer',
    PartyType partyType = PartyType.customer,
    AccountType accountType = AccountType.receivable,
    double currentBalance = 5000.0,
    double creditLimit = 10000.0,
  }) {
    return CreditDebitAccount(
      id: id,
      partyName: partyName,
      partyType: partyType,
      accountType: accountType,
      currentBalance: currentBalance,
      creditLimit: creditLimit,
      dueDate: DateTime.now().add(const Duration(days: 30)),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  static Expense createTestExpense({
    String id = '1',
    String description = 'Test Expense',
    double amount = 1000.0,
    String category = 'Office',
  }) {
    return Expense(
      id: id,
      description: description,
      amount: amount,
      category: category,
      date: DateTime.now(),
      paymentMethod: 'Cash',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}

// Custom Matchers
class AmountMatcher extends Matcher {
  final double expectedAmount;
  
  const AmountMatcher(this.expectedAmount);

  @override
  bool matches(item, Map matchState) {
    if (item is! double) return false;
    return (item - expectedAmount).abs() < 0.01; // Allow for floating point precision
  }

  @override
  Description describe(Description description) {
    return description.add('amount approximately \$expectedAmount');
  }
}

Matcher isAmount(double amount) => AmountMatcher(amount);

// Test Utilities
class TestUtils {
  static Future<void> pump(WidgetTester tester, [Duration? duration]) async {
    await tester.pump(duration ?? const Duration(milliseconds: 100));
  }

  static Future<void> pumpAndSettle(WidgetTester tester, [Duration? timeout]) async {
    await tester.pumpAndSettle(timeout ?? const Duration(seconds: 3));
  }

  static void expectWidgetToExist(Finder finder) {
    expect(finder, findsOneWidget);
  }

  static void expectWidgetNotToExist(Finder finder) {
    expect(finder, findsNothing);
  }

  static void expectMultipleWidgets(Finder finder, int count) {
    expect(finder, findsNWidgets(count));
  }
}

// Database Test Helper
class DatabaseTestHelper {
  static Future<void> clearTestDatabase() async {
    // Implementation would clear test database
    // This is a placeholder for actual database clearing logic
  }

  static Future<void> seedTestData() async {
    // Implementation would seed test database with sample data
    // This is a placeholder for actual data seeding logic
  }
}
