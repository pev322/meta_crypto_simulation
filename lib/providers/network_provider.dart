import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../models/account.dart';
import '../models/transaction.dart';
import '../models/block.dart';
import 'blockchain_provider.dart';

class NetworkProvider extends ChangeNotifier {
  final BlockchainProvider blockchainProvider;

  List<Account> botAccounts = [];
  Timer? _botTimer;
  bool botsActive = false;

  NetworkProvider(this.blockchainProvider) {
    _initializeBots();
  }

  void _initializeBots() {
    botAccounts = List.generate(
      9,
      (index) => Account.generate('Bot Node ${index + 1}'),
    );

    // Insert the Genesis Bot (which holds the pre-mined initial network supply)
    botAccounts.insert(0, blockchainProvider.genesisBot);
  }

  void toggleBots(bool active) {
    botsActive = active;
    if (active) {
      _startBotActivity();
    } else {
      _botTimer?.cancel();
    }
    notifyListeners();
  }

  void _startBotActivity() {
    _botTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!botsActive) return;

      // Randomly create a transaction from a bot that has balance
      var rng = Random();
      var richBots = botAccounts
          .where((bot) => blockchainProvider.getBalance(bot.address) > 0)
          .toList();

      if (richBots.isNotEmpty) {
        var sender = richBots[rng.nextInt(richBots.length)];
        var receiver = botAccounts[rng.nextInt(botAccounts.length)];
        if (sender.address == receiver.address) return;

        double balance = blockchainProvider.getBalance(sender.address);
        double maxAmount = min(balance, 10.0); // Send max 10
        double rawAmount = (rng.nextDouble() * maxAmount * 0.9).clamp(
          0.1,
          double.infinity,
        );
        double amount = double.parse(rawAmount.toStringAsFixed(2));
        
        // Random fee between 0.1 and 1.5
        double rawFee = 0.1 + rng.nextDouble() * 1.4;
        double fee = double.parse(rawFee.toStringAsFixed(2));

        if (balance >= amount + fee) {
          var tx = Transaction(
            txId: '',
            senderAddress: sender.address,
            senderPublicKeyHex: sender.publicKeyHex,
            receiverAddress: receiver.address,
            amount: amount,
            fee: fee,
            timestamp: DateTime.now().millisecondsSinceEpoch,
          );
          tx.sign(sender.privateKey);
          blockchainProvider.addTransactionToMempool(tx);
        }
      }
    });
  }

  /// Simulates 10 nodes validating the block and returns a voting consensus array
  List<Map<String, dynamic>> simulateConsensus(Block candidateBlock) {
    List<Map<String, dynamic>> results = [];

    for (int i = 0; i < botAccounts.length; i++) {
      bool isValid = candidateBlock.isValid(blockchainProvider.difficulty);
      // We could inject false rejections here for pedagogical purposes
      results.add({
        'node': botAccounts[i].name,
        'approved': isValid,
        'reason': isValid
            ? 'Valid'
            : 'Hash does not meet difficulty or invalid Merkle Root',
      });
    }

    return results;
  }
}
