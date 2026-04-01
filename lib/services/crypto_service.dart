import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:elliptic/elliptic.dart';
import 'package:ecdsa/ecdsa.dart';

class CryptoService {
  static final ec = getSecp256k1();

  /// Calculates SHA-256 hash of a given string
  static String sha256Hash(String input) {
    var bytes = utf8.encode(input);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Hashes data returning raw bytes
  static List<int> sha256HashBytes(String input) {
    var bytes = utf8.encode(input);
    return sha256.convert(bytes).bytes;
  }

  /// Generates a new ECDSA secp256k1 key pair
  static PrivateKey generatePrivateKey() {
    return ec.generatePrivateKey();
  }

  /// Converts a public key to a simpler "address" representation
  /// In this simulation, we'll hash the public key hex with SHA256 and take first 40 chars
  static String generateAddress(PublicKey publicKey) {
    final pubHex = publicKey.toHex();
    return sha256Hash(pubHex).substring(0, 40); // Simple 40 char hex address
  }

  /// Signs a generic string message using the given private key
  static Signature signMessage(PrivateKey privateKey, String message) {
    var hashBytes = sha256HashBytes(message);
    return signature(privateKey, hashBytes);
  }

  /// Verifies a signature given a public key, the original message, and the signature itself
  static bool verifySignature(
    PublicKey publicKey,
    String message,
    Signature sig,
  ) {
    var hashBytes = sha256HashBytes(message);
    return verify(publicKey, hashBytes, sig);
  }

  /// Calculates the Merkle Root of a list of transaction hashes
  static String calculateMerkleRoot(List<String> txHashes) {
    if (txHashes.isEmpty) return sha256Hash('');
    if (txHashes.length == 1) return txHashes.first;

    List<String> hashes = List.from(txHashes);

    while (hashes.length > 1) {
      if (hashes.length % 2 != 0) {
        // Duplicate the last element if odd number
        hashes.add(hashes.last);
      }
      List<String> nextLevel = [];
      for (int i = 0; i < hashes.length; i += 2) {
        nextLevel.add(sha256Hash(hashes[i] + hashes[i + 1]));
      }
      hashes = nextLevel;
    }
    return hashes.first;
  }
}
