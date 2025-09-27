# 📖 HisaabPlus Development Guide

**Complete Guide for Developers Contributing to HisaabPlus**

---

## 🎯 **Development Philosophy**

### Core Principles
1. **User-Centric Design**: Every feature should solve real business problems
2. **Security First**: Protect user data at all costs
3. **Performance Matters**: Fast, responsive, and efficient
4. **Test Everything**: Comprehensive testing ensures quality
5. **Document Everything**: Clear documentation for maintainability

---

## 🛠️ **Development Setup**

### Prerequisites
```bash
# Flutter SDK
flutter --version  # Should be 3.16.0+

# Dart SDK
dart --version     # Should be 3.0.0+

# Android Studio / VS Code
# Git for version control
```

### Environment Setup
```bash
# Clone repository
git clone https://github.com/hisaabplus/hisabplusz1.git
cd hisabplusz1

# Install dependencies
flutter pub get

# Generate code (if needed)
flutter packages pub run build_runner build

# Run tests
flutter test

# Start development server
flutter run
```

---

## 📁 **Project Architecture**

### 🏗️ **Architecture Pattern: MVVM + Repository**

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│      View       │    │   ViewModel     │    │     Model       │
│   (Screens)     │◄──►│  (Providers)    │◄──►│  (Data Layer)   │
│                 │    │                 │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                ▲
                                │
                        ┌─────────────────┐
                        │   Repository    │
                        │   (Services)    │
                        └─────────────────┘
                                ▲
                        ┌───────┴───────┐
                        │               │
                ┌─────────────┐ ┌─────────────┐
                │Local Storage│ │Cloud Storage│
                │  (SQLite)   │ │ (Firebase)  │
                └─────────────┘ └─────────────┘
```

### 📂 **Directory Structure**

```
lib/
├── config/                 # Configuration files
│   └── api_keys.dart      # API keys and config
├── models/                 # Data models
│   ├── user_models.dart   # User and authentication
│   ├── invoice.dart       # Invoice models
│   ├── product.dart       # Product models
│   └── financial_models.dart
├── services/              # Business logic layer
│   ├── auth_service.dart  # Authentication
│   ├── database_helper.dart
│   ├── firebase_sync_service.dart
│   └── financial_service.dart
├── providers/             # State management
│   ├── invoice_provider.dart
│   ├── customer_provider.dart
│   └── inventory_provider.dart
├── screens/               # UI screens
│   ├── auth/             # Authentication screens
│   ├── dashboard/        # Dashboard screens
│   ├── invoice/          # Invoice management
│   ├── inventory/        # Inventory screens
│   └── settings/         # Settings screens
├── utils/                # Utilities and helpers
│   ├── validators.dart   # Form validation
│   ├── currency_formatter.dart
│   └── database_helper.dart
└── main.dart             # App entry point
```

---

## 🔧 **Development Guidelines**

### 📝 **Code Style**

#### Dart/Flutter Conventions
```dart
// ✅ Good: Use descriptive names
class InvoiceManagementService {
  Future<List<Invoice>> fetchInvoicesByCustomer(String customerId) async {
    // Implementation
  }
}

// ❌ Bad: Unclear names
class IMS {
  Future<List<dynamic>> fetch(String id) async {
    // Implementation
  }
}
```

#### File Organization
```dart
// File header with description
// Invoice Service - Complete invoice management logic
// Handles CRUD operations, PDF generation, and calculations

import 'package:flutter/foundation.dart';
import '../models/invoice.dart';
import '../utils/database_helper.dart';

// Class definition with clear documentation
/// Service class for managing invoice operations
/// 
/// Provides methods for:
/// - Creating and updating invoices
/// - Generating PDF documents
/// - Calculating totals and taxes
class InvoiceService extends ChangeNotifier {
  // Private fields
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Invoice> _invoices = [];
  
  // Public getters
  List<Invoice> get invoices => _invoices;
  
  // Public methods with documentation
  /// Creates a new invoice and saves to database
  /// 
  /// Returns the created invoice with generated ID
  Future<Invoice> createInvoice(Invoice invoice) async {
    // Implementation
  }
}
```

### 🔒 **Security Guidelines**

#### Environment Variables
```dart
// ✅ Good: Use environment variables
static String get googleApiKey => dotenv.env['GOOGLE_API_KEY'] ?? 'MISSING_API_KEY';

// ❌ Bad: Hardcoded secrets
static const String googleApiKey = 'AIzaSyD...';
```

#### Secure Storage
```dart
// ✅ Good: Use secure storage for sensitive data
static const _storage = FlutterSecureStorage(
  aOptions: AndroidOptions(
    encryptedSharedPreferences: true,
  ),
);

// ❌ Bad: Plain SharedPreferences for sensitive data
final prefs = await SharedPreferences.getInstance();
prefs.setString('password', password); // DON'T DO THIS
```

#### Password Hashing
```dart
// ✅ Good: Hash passwords before storage
String _hashPassword(String password) {
  final bytes = utf8.encode(password);
  final digest = sha256.convert(bytes);
  return digest.toString();
}

// ❌ Bad: Store plain text passwords
// NEVER store passwords in plain text
```

---

## 🧪 **Testing Strategy**

### 🎯 **Testing Pyramid**

```
           ┌─────────────────┐
           │  Integration    │ <- 10%
           │     Tests       │
           └─────────────────┘
         ┌─────────────────────┐
         │   Widget Tests      │ <- 30%
         └─────────────────────┘
       ┌───────────────────────────┐
       │      Unit Tests           │ <- 60%
       └───────────────────────────┘
```

### 📋 **Test Categories**

#### 1. Unit Tests (60% of tests)
```dart
// test/services/auth_service_test.dart
void main() {
  group('AuthService Tests', () {
    late AuthService authService;

    setUp(() {
      authService = AuthService();
    });

    test('should create user account successfully', () async {
      // Arrange
      const name = 'Test User';
      const email = 'test@example.com';
      const password = 'TestPassword123';

      // Act
      final result = await authService.signUp(name, email, password);

      // Assert
      expect(result, true);
      expect(authService.isAuthenticated, true);
    });
  });
}
```

#### 2. Widget Tests (30% of tests)
```dart
// test/widgets/login_screen_test.dart
void main() {
  testWidgets('should display login form elements', (WidgetTester tester) async {
    // Arrange
    await tester.pumpWidget(createLoginScreen());

    // Assert
    expect(find.text('HisaabPlus'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Sign In'), findsOneWidget);
  });
}
```

#### 3. Integration Tests (10% of tests)
```dart
// integration_test/app_test.dart
void main() {
  testWidgets('complete user flow: signup -> create invoice -> logout', (tester) async {
    // Test complete user journey
  });
}
```

### 🎯 **Test Coverage Goals**
- **Overall**: 85%+
- **Services**: 95%+
- **Models**: 90%+
- **Utils**: 95%+
- **Widgets**: 70%+

---

## 🔄 **State Management**

### Provider Pattern Implementation

```dart
// services/financial_service.dart
class FinancialService extends ChangeNotifier {
  List<Expense> _expenses = [];
  
  List<Expense> get expenses => _expenses;
  
  Future<void> addExpense(Expense expense) async {
    _expenses.add(expense);
    await _saveToDatabase(expense);
    notifyListeners(); // Notify UI of changes
  }
}

// main.dart - Provider setup
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => AuthService()),
    ChangeNotifierProvider(create: (_) => FinancialService()),
    ChangeNotifierProvider(create: (_) => InventoryService()),
  ],
  child: MyApp(),
)

// screens/expense_screen.dart - Consuming provider
class ExpenseScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<FinancialService>(
      builder: (context, financialService, child) {
        return ListView.builder(
          itemCount: financialService.expenses.length,
          itemBuilder: (context, index) {
            return ExpenseCard(expense: financialService.expenses[index]);
          },
        );
      },
    );
  }
}
```

---

## 🗄️ **Database Management**

### SQLite Schema Design

```sql
-- Core business tables
CREATE TABLE parties (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  type TEXT NOT NULL,        -- 'customer' | 'vendor'
  phone TEXT,
  email TEXT,
  address TEXT,
  balance REAL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  is_active INTEGER DEFAULT 1
);

CREATE TABLE products (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT,
  category TEXT,
  unit TEXT,
  purchase_price REAL DEFAULT 0,
  selling_price REAL DEFAULT 0,
  stock_quantity INTEGER DEFAULT 0,
  min_stock_level INTEGER DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  is_active INTEGER DEFAULT 1
);

CREATE TABLE invoices (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  invoice_number TEXT NOT NULL UNIQUE,
  party_id INTEGER NOT NULL,
  invoice_date TEXT NOT NULL,
  due_date TEXT,
  subtotal REAL NOT NULL,
  discount REAL DEFAULT 0,
  total REAL NOT NULL,
  paid_amount REAL DEFAULT 0,
  status TEXT DEFAULT 'pending',
  notes TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (party_id) REFERENCES parties (id)
);
```

### Database Helper Implementation

```dart
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'hisaab_plus_v4.db');
    
    return await openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // CRUD operations
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> query(String table, {String? where, List<dynamic>? whereArgs}) async {
    final db = await database;
    return await db.query(table, where: where, whereArgs: whereArgs);
  }
}
```

---

## ☁️ **Firebase Integration**

### Setup and Configuration

```dart
// services/firebase_sync_service.dart
class FirebaseSyncService extends ChangeNotifier {
  FirebaseFirestore? _firestore;
  FirebaseAuth? _auth;
  
  Future<void> initialize() async {
    await Firebase.initializeApp();
    _firestore = FirebaseFirestore.instance;
    _auth = FirebaseAuth.instance;
    
    // Enable offline persistence
    await _firestore!.enablePersistence();
  }

  Future<void> syncAllData() async {
    if (!_isOnline || _isSyncing) return;
    
    _isSyncing = true;
    notifyListeners();
    
    try {
      await syncCustomers();
      await syncProducts();
      await syncInvoices();
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
}
```

### Firestore Data Structure

```
users/{userId}/
├── customers/
│   └── {customerId} { name, phone, email, ... }
├── products/
│   └── {productId} { name, price, stock, ... }
├── invoices/
│   └── {invoiceId} { number, date, items[], ... }
└── expenses/
    └── {expenseId} { amount, category, date, ... }
```

---

## 🎨 **UI/UX Guidelines**

### Material Design 3 Implementation

```dart
// Theme configuration
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1976D2),
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
```

### Component Guidelines

```dart
// Custom widgets with consistent styling
class PKRAmountCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color? color;
  
  const PKRAmountCard({
    required this.title,
    required this.amount,
    this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              PKRFormatter.formatCompact(amount),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: color ?? Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 🚀 **Performance Optimization**

### Database Optimization

```dart
// Use indexed queries
CREATE INDEX idx_invoices_date ON invoices(invoice_date);
CREATE INDEX idx_invoices_party ON invoices(party_id);
CREATE INDEX idx_products_category ON products(category);

// Efficient queries
class InvoiceRepository {
  Future<List<Invoice>> getInvoicesByDateRange(DateTime start, DateTime end) async {
    final db = await DatabaseHelper.instance.database;
    
    // Use parameterized queries for security and performance
    final result = await db.query(
      'invoices',
      where: 'invoice_date BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'invoice_date DESC',
      limit: 50, // Paginate results
    );
    
    return result.map((row) => Invoice.fromMap(row)).toList();
  }
}
```

### Memory Management

```dart
// Dispose resources properly
class InvoiceProvider extends ChangeNotifier {
  StreamSubscription? _syncSubscription;
  
  @override
  void dispose() {
    _syncSubscription?.cancel();
    super.dispose();
  }
}

// Use efficient list builders
ListView.builder(
  itemCount: invoices.length,
  itemBuilder: (context, index) {
    return InvoiceCard(invoice: invoices[index]);
  },
); // Instead of ListView(children: [...])
```

---

## 🔧 **Development Tools**

### Code Generation

```bash
# Generate serialization code
flutter packages pub run build_runner build

# Watch for changes
flutter packages pub run build_runner watch
```

### Debugging

```dart
// Debug logging
void debugPrint(String message) {
  if (kDebugMode) {
    print('🐛 [DEBUG] $message');
  }
}

// Performance monitoring
class PerformanceMonitor {
  static void trackOperation(String name, Function operation) async {
    final stopwatch = Stopwatch()..start();
    try {
      await operation();
    } finally {
      stopwatch.stop();
      debugPrint('⏱️ $name took ${stopwatch.elapsedMilliseconds}ms');
    }
  }
}
```

### Development Commands

```bash
# Code analysis
flutter analyze

# Format code
flutter format .

# Run tests with coverage
flutter test --coverage

# Build for different platforms
flutter build apk --release
flutter build appbundle --release
flutter build web --release
```

---

## 📋 **Git Workflow**

### Branch Strategy

```
main
├── develop
│   ├── feature/user-authentication
│   ├── feature/firebase-sync
│   ├── feature/advanced-reports
│   └── hotfix/critical-bug-fix
└── release/v4.0.0
```

### Commit Convention

```bash
# Format: type(scope): description

feat(auth): add user authentication system
fix(invoice): resolve PDF generation error
docs(api): update API documentation
test(services): add unit tests for financial service
refactor(database): optimize query performance
style(ui): update Material Design 3 components
```

### Pull Request Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Performance improvement

## Testing
- [ ] Unit tests pass
- [ ] Widget tests pass
- [ ] Integration tests pass
- [ ] Manual testing completed

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] No breaking changes
```

---

## 🚀 **Deployment Process**

### Release Checklist

```markdown
### Pre-Release
- [ ] All tests passing
- [ ] Code review completed
- [ ] Version number updated
- [ ] Changelog updated
- [ ] Documentation updated

### Build
- [ ] Release build successful
- [ ] APK size acceptable (<50MB)
- [ ] Performance tested
- [ ] Security scan passed

### Post-Release
- [ ] Play Store submission
- [ ] Release notes published
- [ ] Team notified
- [ ] Monitoring enabled
```

### Build Commands

```bash
# Android Release
flutter clean
flutter pub get
flutter test
flutter build appbundle --release

# Generate signing report
keytool -list -v -keystore android/app/keystore.jks

# Web Release
flutter build web --release --web-renderer canvaskit
```

---

## 📞 **Getting Help**

### Development Support
- **Discord**: [HisaabPlus Developers](https://discord.gg/hisaabplus)
- **Email**: dev@hisaabplus.com
- **Wiki**: [GitHub Wiki](https://github.com/hisaabplus/wiki)

### Code Review Process
1. Create feature branch
2. Implement changes with tests
3. Create pull request
4. Address review feedback
5. Merge after approval

---

**Happy Coding! 🚀**

*© 2024 HisaabPlus Development Team*
