// Unit Tests for FinancialService
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab_plus/services/financial_service.dart';
import 'package:hisaab_plus/models/financial_models.dart';

void main() {
  group('FinancialService Tests', () {
    late FinancialService financialService;

    setUp(() {
      financialService = FinancialService();
    });

    group('Credit/Debit Account Management', () {
      test('should add credit/debit account successfully', () async {
        // Arrange
        final account = CreditDebitAccount(
          id: '1',
          partyName: 'Test Customer',
          partyType: PartyType.customer,
          accountType: AccountType.receivable,
          currentBalance: 5000.0,
          creditLimit: 10000.0,
          dueDate: DateTime.now().add(const Duration(days: 30)),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // Act
        await financialService.addCreditDebitAccount(account);

        // Assert
        expect(financialService.accounts.length, 1);
        expect(financialService.accounts.first.partyName, 'Test Customer');
        expect(financialService.totalReceivables, 5000.0);
      });

      test('should calculate total receivables correctly', () async {
        // Arrange
        final account1 = CreditDebitAccount(
          id: '1',
          partyName: 'Customer 1',
          partyType: PartyType.customer,
          accountType: AccountType.receivable,
          currentBalance: 3000.0,
          creditLimit: 5000.0,
          dueDate: DateTime.now().add(const Duration(days: 30)),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final account2 = CreditDebitAccount(
          id: '2',
          partyName: 'Customer 2',
          partyType: PartyType.customer,
          accountType: AccountType.receivable,
          currentBalance: 2000.0,
          creditLimit: 5000.0,
          dueDate: DateTime.now().add(const Duration(days: 30)),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // Act
        await financialService.addCreditDebitAccount(account1);
        await financialService.addCreditDebitAccount(account2);

        // Assert
        expect(financialService.totalReceivables, 5000.0);
      });

      test('should identify overdue accounts', () async {
        // Arrange
        final overdueAccount = CreditDebitAccount(
          id: '1',
          partyName: 'Overdue Customer',
          partyType: PartyType.customer,
          accountType: AccountType.receivable,
          currentBalance: 1000.0,
          creditLimit: 5000.0,
          dueDate: DateTime.now().subtract(const Duration(days: 5)),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final currentAccount = CreditDebitAccount(
          id: '2',
          partyName: 'Current Customer',
          partyType: PartyType.customer,
          accountType: AccountType.receivable,
          currentBalance: 2000.0,
          creditLimit: 5000.0,
          dueDate: DateTime.now().add(const Duration(days: 30)),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // Act
        await financialService.addCreditDebitAccount(overdueAccount);
        await financialService.addCreditDebitAccount(currentAccount);

        // Assert
        expect(financialService.overdueAccounts.length, 1);
        expect(financialService.overdueAccounts.first.partyName, 'Overdue Customer');
      });
    });

    group('Expense Management', () {
      test('should add expense successfully', () async {
        // Arrange
        final expense = Expense(
          id: '1',
          description: 'Office Rent',
          amount: 25000.0,
          category: 'Rent',
          date: DateTime.now(),
          paymentMethod: 'Bank Transfer',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // Act
        await financialService.addExpense(expense);

        // Assert
        expect(financialService.expenses.length, 1);
        expect(financialService.expenses.first.description, 'Office Rent');
        expect(financialService.totalExpenses, 25000.0);
      });

      test('should calculate total expenses correctly', () async {
        // Arrange
        final expense1 = Expense(
          id: '1',
          description: 'Office Rent',
          amount: 25000.0,
          category: 'Rent',
          date: DateTime.now(),
          paymentMethod: 'Bank Transfer',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final expense2 = Expense(
          id: '2',
          description: 'Electricity Bill',
          amount: 5000.0,
          category: 'Utilities',
          date: DateTime.now(),
          paymentMethod: 'Cash',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // Act
        await financialService.addExpense(expense1);
        await financialService.addExpense(expense2);

        // Assert
        expect(financialService.totalExpenses, 30000.0);
      });
    });

    group('Payment Reminders', () {
      test('should add payment reminder successfully', () async {
        // Arrange
        final reminder = PaymentReminder(
          id: '1',
          partyName: 'Test Customer',
          amount: 5000.0,
          dueDate: DateTime.now().add(const Duration(days: 5)),
          reminderDate: DateTime.now().add(const Duration(days: 3)),
          message: 'Payment reminder for Invoice #001',
          isRecurring: false,
          isSent: false,
          createdAt: DateTime.now(),
        );

        // Act
        await financialService.addPaymentReminder(reminder);

        // Assert
        expect(financialService.paymentReminders.length, 1);
        expect(financialService.pendingReminders.length, 1);
      });

      test('should filter pending reminders', () async {
        // Arrange
        final pendingReminder = PaymentReminder(
          id: '1',
          partyName: 'Customer 1',
          amount: 5000.0,
          dueDate: DateTime.now().add(const Duration(days: 5)),
          reminderDate: DateTime.now().add(const Duration(days: 3)),
          message: 'Payment reminder',
          isRecurring: false,
          isSent: false,
          createdAt: DateTime.now(),
        );

        final sentReminder = PaymentReminder(
          id: '2',
          partyName: 'Customer 2',
          amount: 3000.0,
          dueDate: DateTime.now().add(const Duration(days: 10)),
          reminderDate: DateTime.now().add(const Duration(days: 8)),
          message: 'Payment reminder',
          isRecurring: false,
          isSent: true,
          createdAt: DateTime.now(),
        );

        // Act
        await financialService.addPaymentReminder(pendingReminder);
        await financialService.addPaymentReminder(sentReminder);

        // Assert
        expect(financialService.paymentReminders.length, 2);
        expect(financialService.pendingReminders.length, 1);
        expect(financialService.pendingReminders.first.partyName, 'Customer 1');
      });
    });

    group('Financial Summary', () {
      test('should generate accurate financial summary', () async {
        // Arrange
        final receivableAccount = CreditDebitAccount(
          id: '1',
          partyName: 'Customer',
          partyType: PartyType.customer,
          accountType: AccountType.receivable,
          currentBalance: 10000.0,
          creditLimit: 15000.0,
          dueDate: DateTime.now().add(const Duration(days: 30)),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final payableAccount = CreditDebitAccount(
          id: '2',
          partyName: 'Vendor',
          partyType: PartyType.vendor,
          accountType: AccountType.payable,
          currentBalance: -5000.0, // Negative for payable
          creditLimit: 10000.0,
          dueDate: DateTime.now().add(const Duration(days: 30)),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final expense = Expense(
          id: '1',
          description: 'Office Supplies',
          amount: 2000.0,
          category: 'Office',
          date: DateTime.now(),
          paymentMethod: 'Cash',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        // Act
        await financialService.addCreditDebitAccount(receivableAccount);
        await financialService.addCreditDebitAccount(payableAccount);
        await financialService.addExpense(expense);

        // Assert
        expect(financialService.totalReceivables, 10000.0);
        expect(financialService.totalPayables, 5000.0);
        expect(financialService.totalExpenses, 2000.0);
      });
    });
  });
}
