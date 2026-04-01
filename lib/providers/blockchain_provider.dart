import 'package:flutter/material.dart';
import '../models/block.dart';
import '../models/transaction.dart';
import '../models/account.dart';

class BlockchainProvider extends ChangeNotifier {
  List<Block> chain = [];
  List<Transaction> mempool = [];
  Map<String, double> balances = {};

  late Account genesisBot;

  // Complexity configuration
  int difficulty = 2; // Find hash starting with 2 zeroes
  double blockReward = 50.0;
  int blockTxLimit = 5;

  BlockchainProvider() {
    genesisBot = Account.generate('Genesis Bot');
    _createGenesisBlock();
  }

  void _createGenesisBlock() {
    var genesisTx = Transaction.coinbase(genesisBot.address, 10000.0);
    
    var genesisBlock = Block(
      index: 0,
      previousHash: '0',
      timestamp: DateTime.now().millisecondsSinceEpoch,
      transactions: [genesisTx],
    );
    genesisBlock.mine(difficulty);
    chain.add(genesisBlock);

    // Bootstrap the legitimate balance for the Genesis block
    balances[genesisBot.address] = genesisTx.amount;
  }

  /// Adds a transaction to the mempool
  bool addTransactionToMempool(Transaction tx) {
    if (!tx.isValid()) return false;

    // Check balance for non-coinbase transactions
    if (!tx.isCoinbase) {
      double currentBalance = getBalance(tx.senderAddress);

      // Calculate pending balances in mempool
      double pendingAmount = 0;
      for (var pendingTx in mempool.where(
        (t) => t.senderAddress == tx.senderAddress,
      )) {
        pendingAmount += pendingTx.amount + pendingTx.fee;
      }

      if (currentBalance < (tx.amount + tx.fee + pendingAmount)) {
        return false; // Insufficient funds or already locked in mempool
      }
    }

    mempool.add(tx);
    // Sort transactions by fee (descending)
    mempool.sort((a, b) => b.fee.compareTo(a.fee));
    notifyListeners();
    return true;
  }

  void removeTransactionFromMempool(String txId) {
    mempool.removeWhere((tx) => tx.txId == txId);
    notifyListeners();
  }

  /// Calculates real-time balance for an address
  double getBalance(String address) {
    return balances[address] ?? 0.0;
  }

  /// Creates a Candidate Block to be mined
  Block createCandidateBlock(String minerAddress, {Set<String>? selectedTxIds}) {
    List<Transaction> txsToInclude = [];
    double totalFees = 0;

    if (selectedTxIds != null) {
      // Miner explicitly selected transactions
      for (var tx in mempool) {
        if (selectedTxIds.contains(tx.txId)) {
          txsToInclude.add(tx);
          totalFees += tx.fee;
        }
      }
    } else {
      // Auto fallback: Select highest fee transactions up to the limit
      var sortedPool = List<Transaction>.from(mempool);
      sortedPool.sort((a, b) => b.fee.compareTo(a.fee));
      for (var tx in sortedPool.take(blockTxLimit)) {
        txsToInclude.add(tx);
        totalFees += tx.fee;
      }
    }

    double totalReward = blockReward + totalFees;
    var coinbaseTx = Transaction.coinbase(minerAddress, totalReward);

    txsToInclude.insert(0, coinbaseTx);

    return Block(
      index: chain.length,
      previousHash: chain.last.hash,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      transactions: txsToInclude,
    );
  }

  /// Adds a mined block to the blockchain and updates global state
  bool addBlock(Block block) {
    if (block.index != chain.length) return false;
    if (block.previousHash != chain.last.hash) return false;
    if (!block.isValid(difficulty)) return false;

    // Process balances changes
    for (var tx in block.transactions) {
      if (!tx.isCoinbase) {
        balances[tx.senderAddress] =
            (balances[tx.senderAddress] ?? 0.0) - (tx.amount + tx.fee);
      }
      balances[tx.receiverAddress] =
          (balances[tx.receiverAddress] ?? 0.0) + tx.amount;
    }

    // Remove processed transactions from Mempool
    var minedTxIds = block.transactions.map((t) => t.txId).toSet();
    mempool.removeWhere((tx) => minedTxIds.contains(tx.txId));

    chain.add(block);

    // Reward halving logic: Every 2 blocks, halve the initial reward
    if (block.index > 0 && block.index % 2 == 0) {
      blockReward = blockReward / 2;
    }

    notifyListeners();
    return true;
  }
}
