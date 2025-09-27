# 🔧 HisaabPlus API Documentation
**Technical Reference for Developers**

*Version 4.0 | Updated: December 2024*

---

## 📋 Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Database Schema](#database-schema)
3. [Service APIs](#service-apis)
4. [Models & Data Structures](#models--data-structures)
5. [Authentication System](#authentication-system)
6. [Firebase Integration](#firebase-integration)
7. [Error Handling](#error-handling)
8. [Testing Framework](#testing-framework)

---

## 🏗️ Architecture Overview

### 🎯 Design Patterns
- **MVVM Architecture** - Model-View-ViewModel pattern
- **Provider State Management** - Reactive state updates
- **Repository Pattern** - Data access abstraction
- **Singleton Services** - Centralized business logic

### 📱 Tech Stack
```yaml
Framework: Flutter 3.16+
Language: Dart 3.0+
Database: SQLite (local) + Firestore (cloud)
State Management: Provider + Riverpod
Authentication: Custom + Firebase Auth
Storage: flutter_secure_storage
```

### 🗂️ Project Structure
```
lib/
├── config/          # API keys and configuration
├── models/          # Data models and entities
├── services/        # Business logic services
├── providers/       # State management providers
├── screens/         # UI screens and widgets
├── utils/          # Utilities and helpers
└── web_dashboard/  # Web interface
```

---

## 🗄️ Database Schema

### 📊 Core Tables

#### **parties** Table
```sql
CREATE TABLE parties (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  type TEXT NOT NULL,           -- 'customer' | 'vendor'
  phone TEXT,
  email TEXT,
  address TEXT,
  balance REAL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  is_active INTEGER DEFAULT 1
);
```

#### **products** Table
```sql
CREATE TABLE products (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT,
  barcode TEXT,
  category TEXT,
  unit TEXT,
  purchase_price REAL DEFAULT 0,
  selling_price REAL DEFAULT 0,
  stock_quantity INTEGER DEFAULT 0,
  min_stock_level INTEGER DEFAULT 0,
  image_path TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  is_active INTEGER DEFAULT 1
);
```

#### **invoices** Table
```sql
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
  status TEXT DEFAULT 'pending',  -- 'pending' | 'paid' | 'overdue'
  notes TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (party_id) REFERENCES parties (id)
);
```

#### **invoice_items** Table
```sql
CREATE TABLE invoice_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  invoice_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  quantity INTEGER NOT NULL,
  unit_price REAL NOT NULL,
  total_price REAL NOT NULL,
  FOREIGN KEY (invoice_id) REFERENCES invoices (id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products (id)
);
```

---

## 🛠️ Service APIs

### 🔐 AuthService

#### **Class Definition**
```dart
class AuthService extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  User? _currentUser;
  bool _isAuthenticated = false;
}
```

#### **Methods**

##### `signUp(String name, String email, String password)`
```dart
Future<bool> signUp(String name, String email, String password) async {
  // Creates new user account with encrypted password
  // Returns: true if successful, throws exception if failed
}
```

##### `login(String email, String password)`
```dart
Future<bool> login(String email, String password) async {
  // Authenticates user credentials
  // Returns: true if successful, throws exception if failed
}
```

##### `logout()`
```dart
Future<void> logout() async {
  // Clears user session and secure storage
}
```

### 💰 FinancialService

#### **Class Definition**
```dart
class FinancialService extends ChangeNotifier {
  List<CreditDebitAccount> _accounts = [];
  List<Expense> _expenses = [];
  List<PaymentReminder> _paymentReminders = [];
}
```

#### **Key Methods**

##### `addCreditDebitAccount(CreditDebitAccount account)`
```dart
Future<void> addCreditDebitAccount(CreditDebitAccount account) async {
  // Adds new credit/debit account
  // Automatically saves to secure storage
}
```

##### `getFinancialSummary()`
```dart
Map<String, double> getFinancialSummary() {
  return {
    'totalReceivables': totalReceivables,
    'totalPayables': totalPayables,
    'totalExpenses': totalExpenses,
    'netPosition': totalReceivables - totalPayables,
  };
}
```

### 📦 InventoryService

#### **Class Definition**
```dart
class InventoryService extends ChangeNotifier {
  List<Product> _products = [];
  List<StockMovement> _stockMovements = [];
  Map<String, int> _stockLevels = {};
}
```

#### **Core Methods**

##### `addProduct(Product product)`
```dart
Future<void> addProduct(Product product) async {
  // Adds product to inventory
  // Validates data and saves to database
}
```

##### `updateStock(String productId, int quantity, String type)`
```dart
Future<void> updateStock(String productId, int quantity, String type) async {
  // Updates product stock levels
  // type: 'increase' | 'decrease' | 'adjust'
  // Creates stock movement record
}
```

##### `getLowStockProducts()`
```dart
List<Product> getLowStockProducts() {
  // Returns products below minimum stock level
  return _products.where((p) => p.stockQuantity <= p.minStockLevel).toList();
}
```

---

## 📊 Models & Data Structures

### 👤 User Model

```dart
class User {
  final String id;
  final String name;
  final String email;
  final String password; // Hashed
  final UserRole role;
  final DateTime createdAt;
  final bool isActive;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'password': password,
    'role': role.toString(),
    'createdAt': createdAt.toIso8601String(),
    'isActive': isActive,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    password: json['password'],
    role: UserRole.values.firstWhere((r) => r.toString() == json['role']),
    createdAt: DateTime.parse(json['createdAt']),
    isActive: json['isActive'] ?? true,
  );
}

enum UserRole { owner, manager, staff, accountant, viewer }
```

### 🧾 Invoice Model

```dart
class Invoice {
  final String id;
  final String invoiceNumber;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final DateTime date;
  final DateTime dueDate;
  final List<InvoiceItem> items;
  final double subtotal;
  final double total;
  final String status;
  final String? notes;

  Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail = '',
    required this.date,
    required this.dueDate,
    required this.items,
    required this.subtotal,
    required this.total,
    this.status = 'pending',
    this.notes,
  });
}

class InvoiceItem {
  final String id;
  final String invoiceId;
  final String productName;
  final String description;
  final int quantity;
  final double rate;
  final double amount;

  InvoiceItem({
    required this.id,
    required this.invoiceId,
    required this.productName,
    required this.description,
    required this.quantity,
    required this.rate,
    required this.amount,
  });
}
```

### 📦 Product Model

```dart
class Product {
  final String id;
  final String name;
  final String description;
  final String? barcode;
  final String category;
  final String unit;
  final double purchasePrice;
  final double sellingPrice;
  final int stockQuantity;
  final int minStockLevel;
  final String? imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  Product({
    required this.id,
    required this.name,
    required this.description,
    this.barcode,
    required this.category,
    required this.unit,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.stockQuantity,
    required this.minStockLevel,
    this.imagePath,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  // Calculate profit margin
  double get profitMargin {
    if (purchasePrice == 0) return 0;
    return ((sellingPrice - purchasePrice) / purchasePrice) * 100;
  }

  // Check if stock is low
  bool get isLowStock => stockQuantity <= minStockLevel;
}
```

---

## 🔐 Authentication System

### 🛡️ Security Implementation

#### **Password Hashing**
```dart
String _hashPassword(String password) {
  final bytes = utf8.encode(password);
  final digest = sha256.convert(bytes);
  return digest.toString();
}
```

#### **Secure Storage**
```dart
static const _storage = FlutterSecureStorage(
  aOptions: AndroidOptions(
    encryptedSharedPreferences: true,
  ),
  iOptions: IOSOptions(
    accessibility: IOSAccessibility.first_unlock_this_device,
  ),
);
```

### 🔑 Role-Based Access Control

#### **Permissions System**
```dart
enum Permission {
  viewDashboard, editDashboard,
  createInvoice, editInvoice, deleteInvoice, viewInvoice,
  manageInventory, viewInventory, adjustStock,
  viewReports, editReports, manageAccounts,
  manageUsers, viewUsers,
  manageSettings, viewSettings,
  manageBackup, accessAuditTrail, manageIntegrations,
}

class RolePermissions {
  static List<Permission> getDefaultPermissions(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return Permission.values; // All permissions
      case UserRole.manager:
        return [
          Permission.viewDashboard, Permission.editDashboard,
          Permission.createInvoice, Permission.editInvoice, Permission.viewInvoice,
          Permission.manageInventory, Permission.viewInventory, Permission.adjustStock,
          Permission.viewReports, Permission.editReports, Permission.manageAccounts,
          Permission.viewUsers, Permission.viewSettings, Permission.accessAuditTrail,
        ];
      // ... other roles
    }
  }
}
```

---

## ☁️ Firebase Integration

### 🔄 Real-time Sync Service

#### **Initialization**
```dart
class FirebaseSyncService extends ChangeNotifier {
  FirebaseFirestore? _firestore;
  FirebaseAuth? _auth;
  bool _isOnline = false;
  bool _isSyncing = false;

  Future<void> initialize() async {
    await Firebase.initializeApp();
    _firestore = FirebaseFirestore.instance;
    _auth = FirebaseAuth.instance;
    
    // Enable offline persistence
    await _firestore!.enablePersistence();
    
    // Listen to connectivity changes
    Connectivity().onConnectivityChanged.listen(_onConnectivityChanged);
  }
}
```

#### **Data Synchronization**
```dart
Future<void> syncAllData() async {
  if (!_isOnline || _isSyncing) return;
  
  _isSyncing = true;
  notifyListeners();
  
  try {
    await authenticateAnonymously();
    
    // Sync in order
    await syncCustomers();
    await syncProducts();
    await syncInvoices();
    await syncExpenses();
    
    _lastSyncTime = DateTime.now();
  } catch (e) {
    debugPrint('Sync error: $e');
  } finally {
    _isSyncing = false;
    notifyListeners();
  }
}
```

### 📡 Firestore Schema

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

## ❌ Error Handling

### 🚨 Exception Classes

```dart
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'AppException: $message';
}

class AuthenticationException extends AppException {
  AuthenticationException(String message) : super(message, code: 'AUTH_ERROR');
}

class DatabaseException extends AppException {
  DatabaseException(String message) : super(message, code: 'DB_ERROR');
}

class NetworkException extends AppException {
  NetworkException(String message) : super(message, code: 'NETWORK_ERROR');
}
```

### 🛠️ Error Handler Service

```dart
class ErrorHandlerService {
  static void handleError(dynamic error, {String? context}) {
    String message = 'An unexpected error occurred';
    
    if (error is AppException) {
      message = error.message;
    } else if (error is FirebaseException) {
      message = _getFirebaseErrorMessage(error.code);
    } else if (error is SocketException) {
      message = 'No internet connection available';
    }
    
    // Log error
    debugPrint('Error in $context: $message');
    
    // Show user-friendly message
    _showErrorToUser(message);
  }

  static String _getFirebaseErrorMessage(String code) {
    switch (code) {
      case 'network-request-failed':
        return 'Network connection failed. Please check your internet.';
      case 'permission-denied':
        return 'You do not have permission to perform this action.';
      default:
        return 'A server error occurred. Please try again later.';
    }
  }
}
```

---

## 🧪 Testing Framework

### 📝 Unit Tests Structure

```dart
// test/services/auth_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab_plus/services/auth_service.dart';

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
      expect(authService.currentUser?.name, name);
    });

    test('should fail with invalid email', () async {
      // Arrange
      const name = 'Test User';
      const email = 'invalid-email';
      const password = 'TestPassword123';

      // Act & Assert
      expect(
        () => authService.signUp(name, email, password),
        throwsA(isA<AuthenticationException>()),
      );
    });
  });
}
```

### 🖼️ Widget Tests

```dart
// test/screens/login_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:hisaab_plus/screens/auth/login_screen.dart';
import 'package:hisaab_plus/services/auth_service.dart';

void main() {
  group('LoginScreen Widget Tests', () {
    testWidgets('should display login form elements', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider(
            create: (_) => AuthService(),
            child: const LoginScreen(),
          ),
        ),
      );

      // Assert
      expect(find.text('HisaabPlus'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2)); // Email + Password
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Don\'t have an account? Sign Up'), findsOneWidget);
    });

    testWidgets('should validate email field', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider(
            create: (_) => AuthService(),
            child: const LoginScreen(),
          ),
        ),
      );

      // Act
      await tester.enterText(find.byType(TextFormField).first, 'invalid-email');
      await tester.tap(find.text('Sign In'));
      await tester.pump();

      // Assert
      expect(find.text('Please enter a valid email address'), findsOneWidget);
    });
  });
}
```

### 🔄 Integration Tests

```dart
// integration_test/app_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hisaab_plus/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('HisaabPlus Integration Tests', () {
    testWidgets('complete user flow: signup -> create invoice -> logout', (WidgetTester tester) async {
      // Start app
      app.main();
      await tester.pumpAndSettle();

      // 1. Sign up
      await tester.tap(find.text('Don\'t have an account? Sign Up'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('name_field')), 'Test User');
      await tester.enterText(find.byKey(const Key('email_field')), 'test@example.com');
      await tester.enterText(find.byKey(const Key('password_field')), 'TestPassword123');
      
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      // 2. Verify dashboard
      expect(find.text('Enhanced Dashboard'), findsOneWidget);

      // 3. Create invoice
      await tester.tap(find.text('Invoice'));
      await tester.pumpAndSettle();
      
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      
      // Fill invoice details
      await tester.enterText(find.byKey(const Key('customer_name')), 'Test Customer');
      await tester.enterText(find.byKey(const Key('customer_phone')), '03001234567');
      
      await tester.tap(find.text('Save Invoice'));
      await tester.pumpAndSettle();

      // 4. Verify invoice created
      expect(find.text('Invoice created successfully'), findsOneWidget);

      // 5. Logout
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Logout')); // Confirm
      await tester.pumpAndSettle();

      // 6. Verify back to login
      expect(find.text('Sign In'), findsOneWidget);
    });
  });
}
```

---

## 📚 API Reference Summary

### 🔗 Quick Reference

| Service | Key Methods | Purpose |
|---------|-------------|----------|
| `AuthService` | `signUp()`, `login()`, `logout()` | User authentication |
| `FinancialService` | `addAccount()`, `getFinancialSummary()` | Financial management |
| `InventoryService` | `addProduct()`, `updateStock()`, `getLowStockProducts()` | Inventory control |
| `FirebaseSyncService` | `syncAllData()`, `forcSync()` | Cloud synchronization |
| `PDFService` | `generateInvoicePDF()`, `generateReport()` | Document generation |
| `DatabaseHelper` | `insert()`, `query()`, `update()`, `delete()` | Database operations |

### 🎯 Best Practices

1. **Error Handling**: Always wrap service calls in try-catch blocks
2. **State Management**: Use `notifyListeners()` after state changes
3. **Data Validation**: Validate input before service calls
4. **Security**: Never store sensitive data in plain text
5. **Performance**: Use pagination for large data sets
6. **Testing**: Write tests for all critical business logic

---

**This documentation provides comprehensive technical reference for HisaabPlus v4.0**

*© 2024 HisaabPlus Development Team. All rights reserved.*
