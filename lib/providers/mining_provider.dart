import 'package:flutter/material.dart';
import 'dart:async';
import '../models/block.dart';
import 'blockchain_provider.dart';

class MiningProvider extends ChangeNotifier {
  final BlockchainProvider blockchainProvider;

  bool isMining = false;
  int currentNonce = 0;
  String currentHash = '';

  // Mining stats
  int hashesPerSecond = 0;

  MiningProvider(this.blockchainProvider);

  void startMining(String minerAddress, {Set<String>? selectedTxIds}) async {
    if (isMining) return;

    isMining = true;
    currentNonce = 0;
    hashesPerSecond = 0;

    notifyListeners();

    Block candidateBlock = blockchainProvider.createCandidateBlock(
      minerAddress,
      selectedTxIds: selectedTxIds,
    );
    candidateBlock.buildMerkleRoot();

    String target = List.filled(blockchainProvider.difficulty, '0').join();

    int lastYieldTime = DateTime.now().millisecondsSinceEpoch;
    int hashCount = 0;

    while (isMining) {
      candidateBlock.nonce = currentNonce;
      candidateBlock.calculateHash();
      currentHash = candidateBlock.hash;
      hashCount++;

      // Check success
      if (currentHash.startsWith(target)) {
        isMining = false;
        notifyListeners();
        // Return block to Blockchain via consensus mechanism ideally, or direct for now
        break;
      }

      currentNonce++;

      // Yield frame every 50ms so UI doesn't freeze (and recalculate Hashrate)
      var now = DateTime.now().millisecondsSinceEpoch;
      if (now - lastYieldTime > 50) {
        hashesPerSecond = ((hashCount / (now - lastYieldTime)) * 1000).toInt();
        hashCount = 0;
        lastYieldTime = now;
        notifyListeners();
        await Future.delayed(
          Duration(milliseconds: 1),
        ); // let main loop process UI events
      }
    }

    if (!isMining && currentHash.startsWith(target)) {
      // Successfully mined if not stopped
      blockchainProvider.addBlock(candidateBlock);
    }
  }

  void stopMining() {
    isMining = false;
    notifyListeners();
  }
}
