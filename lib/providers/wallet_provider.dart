import 'package:flutter/material.dart';
import '../models/account.dart';

class WalletProvider extends ChangeNotifier {
  List<Account> userAccounts = [];
  Account? activeWallet;

  void createAccount(String name) {
    if (name.isEmpty) return;
    var acc = Account.generate(name);
    userAccounts.add(acc);
    notifyListeners();
  }

  void loginAs(Account account) {
    activeWallet = account;
    if (!userAccounts.any((a) => a.address == account.address)) {
      userAccounts.add(account);
    }
    notifyListeners();
  }

  void logout() {
    activeWallet = null;
    notifyListeners();
  }
}
