import 'dart:io';

import 'package:bank_app/src/constants.dart';
import 'package:bank_app/src/internal.dart';

void main() {
  final accounts = <BankAccount>[
    BankAccount(
      accountNumber: '10010001',
      ownerName: 'Alex Morgan',
      email: 'alex@example.com',
      accountType: 'Checking',
      balance: 1250.00,
      openedAt: DateTime(2023, 5, 12),
    ),
    BankAccount(
      accountNumber: '10010002',
      ownerName: 'Sam Rivera',
      email: 'sam@example.com',
      accountType: 'Savings',
      balance: 4800.50,
      openedAt: DateTime(2024, 2, 8),
    ),
  ];
  var nextAccountNumber = 10010003;
  var isRunning = true;

  print(AppConstants.welcomeMessage);
  while (isRunning) {
    print('\n${AppConstants.mainMenuTitle}');
    print(AppConstants.menuOption1);
    print(AppConstants.menuOption2);
    print(AppConstants.menuOption3);
    print(AppConstants.menuOption4);
    print(AppConstants.menuOption5);
    print(AppConstants.menuOption6);
    print(AppConstants.menuOption7);
    print(AppConstants.menuOption8);
    stdout.write(AppConstants.menuPrompt);

    switch (stdin.readLineSync()) {
      case '1':
        listAccounts(accounts);
      case '2':
        nextAccountNumber = openAccount(accounts, nextAccountNumber);
      case '3':
        showAccountData(accounts);
      case '4':
        showBalance(accounts);
      case '5':
        processTransaction(accounts, isDeposit: true);
      case '6':
        processTransaction(accounts, isDeposit: false);
      case '7':
        closeAccount(accounts);
      case '8':
        print(AppConstants.sessionExitMessage);
        isRunning = false;
      case null:
        isRunning = false;
      default:
        print(AppConstants.invalidMenuChoiceError);
    }
  }
}

void listAccounts(List<BankAccount> accounts) {
  print('\n--- Accounts ---');
  if (accounts.isEmpty) {
    print(AppConstants.noAccountsMessage);
    return;
  }
  for (final account in accounts) {
    print(account);
  }
}

int openAccount(List<BankAccount> accounts, int nextAccountNumber) {
  stdout.write(AppConstants.ownerNamePrompt);
  final ownerName = stdin.readLineSync()?.trim() ?? '';
  stdout.write(AppConstants.emailPrompt);
  final email = stdin.readLineSync()?.trim() ?? '';
  stdout.write(AppConstants.accountTypePrompt);
  final accountType = stdin.readLineSync()?.trim() ?? '';
  stdout.write(AppConstants.amountPrompt);
  final initialDeposit = parseAmount(stdin.readLineSync());

  if (ownerName.isEmpty || email.isEmpty || accountType.isEmpty) {
    print('Name, email, and account type are required.');
    return nextAccountNumber;
  }
  if (initialDeposit == null || initialDeposit < 0) {
    print('Enter a valid initial balance (zero or more).');
    return nextAccountNumber;
  }

  final account = BankAccount(
    accountNumber: nextAccountNumber.toString(),
    ownerName: ownerName,
    email: email,
    accountType: accountType,
    balance: initialDeposit,
  );
  accounts.add(account);
  print(
    '${AppConstants.accountCreatedMessage} Number: ${account.accountNumber}',
  );
  return nextAccountNumber + 1;
}

void showAccountData(List<BankAccount> accounts) {
  final account = promptForAccount(accounts);
  if (account == null) return;
  print('\n--- Account Data ---');
  print('Account number: ${account.accountNumber}');
  print('Account holder: ${account.ownerName}');
  print('Email: ${account.email}');
  print('Type: ${account.accountType}');
  print('Opened: ${account.openedAt.toIso8601String().split('T').first}');
  print('Status: ${account.isActive ? 'Active' : 'Closed'}');
  print('Balance: ${formatCurrency(account.balance)}');
}

void showBalance(List<BankAccount> accounts) {
  final account = promptForAccount(accounts);
  if (account != null) {
    print(
      'Balance for ${account.accountNumber}: ${formatCurrency(account.balance)}',
    );
  }
}

void processTransaction(List<BankAccount> accounts, {required bool isDeposit}) {
  final account = promptForAccount(accounts);
  if (account == null) return;
  if (!account.isActive) {
    print(AppConstants.accountClosedMessage);
    return;
  }

  stdout.write(AppConstants.amountPrompt);
  final amount = parseAmount(stdin.readLineSync());
  if (amount == null || amount <= 0) {
    print(AppConstants.invalidAmountMessage);
    return;
  }

  final completed = isDeposit
      ? account.deposit(amount)
      : account.withdraw(amount);
  if (!completed) {
    print(AppConstants.insufficientFundsMessage);
    return;
  }
  print(
    isDeposit
        ? AppConstants.depositSuccessMessage
        : AppConstants.withdrawalSuccessMessage,
  );
  print('New balance: ${formatCurrency(account.balance)}');
}

void closeAccount(List<BankAccount> accounts) {
  final account = promptForAccount(accounts);
  if (account == null) return;
  if (!account.isActive) {
    print(AppConstants.accountClosedMessage);
    return;
  }
  if (account.balance != 0) {
    print(
      'Transfer or withdraw the remaining balance before closing this account.',
    );
    return;
  }
  account.close();
  print(AppConstants.accountClosedSuccessMessage);
}

BankAccount? promptForAccount(List<BankAccount> accounts) {
  stdout.write(AppConstants.accountNumberPrompt);
  final accountNumber = stdin.readLineSync()?.trim() ?? '';
  final account = findAccountByNumber(accounts, accountNumber);
  if (account == null) print(AppConstants.accountNotFoundMessage);
  return account;
}
