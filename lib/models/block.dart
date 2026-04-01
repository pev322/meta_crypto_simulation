import 'transaction.dart';
import '../services/crypto_service.dart';

class Block {
  final int index;
  final String previousHash;
  final int timestamp;
  final List<Transaction> transactions;
  String merkleRoot;
  int nonce;
  String hash;

  Block({
    required this.index,
    required this.previousHash,
    required this.timestamp,
    required this.transactions,
    this.merkleRoot = '',
    this.nonce = 0,
    this.hash = '',
  });

  /// Prepares the block by building the Merkle Root from its transactions.
  void buildMerkleRoot() {
    List<String> txHashes = transactions.map((tx) => tx.txId).toList();
    merkleRoot = CryptoService.calculateMerkleRoot(txHashes);
  }

  /// Returns the string representation of block contents to hash.
  String get blockDataToHash {
    return '$index$previousHash$timestamp$merkleRoot$nonce';
  }

  /// Calculates the current block hash.
  void calculateHash() {
    hash = CryptoService.sha256Hash(blockDataToHash);
  }

  /// Mines the block manually given a difficulty (target string like '0000').
  /// In a real app we'd offload this to an Isolate.
  String mine(int difficultyLength) {
    buildMerkleRoot();
    String target = List.filled(difficultyLength, '0').join();

    do {
      nonce++;
      calculateHash();
    } while (!hash.startsWith(target));

    return hash;
  }

  /// Verifies block integrity.
  bool isValid(int difficultyLength) {
    String target = List.filled(difficultyLength, '0').join();
    if (!hash.startsWith(target)) return false;

    // Check computed hash
    if (hash != CryptoService.sha256Hash(blockDataToHash)) return false;

    // Check merkle root matches current txs
    List<String> txHashes = transactions.map((tx) => tx.txId).toList();
    if (merkleRoot != CryptoService.calculateMerkleRoot(txHashes)) return false;

    return true;
  }
}
