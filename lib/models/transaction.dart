import 'package:ecdsa/ecdsa.dart';
import 'package:elliptic/elliptic.dart';
import '../services/crypto_service.dart';

class Transaction {
  String txId;
  final String senderAddress;
  final String senderPublicKeyHex;
  final String receiverAddress;
  final double amount;
  final double fee;
  final int timestamp;
  String signatureAsn1Hex; // Signature encoded as ASN.1 Hex

  Transaction({
    required this.txId,
    required this.senderAddress,
    required this.senderPublicKeyHex,
    required this.receiverAddress,
    required this.amount,
    required this.fee,
    required this.timestamp,
    this.signatureAsn1Hex = '',
  });

  /// The raw data of the transaction to be hashed and signed.
  String get txDataToSign {
    return '$senderAddress$senderPublicKeyHex$receiverAddress$amount$fee$timestamp';
  }

  /// Calculates the TXID (hash of the transaction data)
  void calculateTxId() {
    this.txId = CryptoService.sha256Hash(txDataToSign);
  }

  /// Signs the transaction, generates txId and signature
  void sign(PrivateKey privateKey) {
    calculateTxId();
    final sig = CryptoService.signMessage(privateKey, txDataToSign);
    signatureAsn1Hex = sig.toASN1Hex();
  }

  /// Verifies transaction signature.
  bool isValid() {
    if (isCoinbase) return true; // Coinbase has no standard signature
    if (signatureAsn1Hex.isEmpty) return false;

    // 1. Verify that senderAddress is generated from senderPublicKeyHex
    final pubKey = PublicKey.fromHex(CryptoService.ec, senderPublicKeyHex);
    final expectedAddress = CryptoService.generateAddress(pubKey);
    if (expectedAddress != senderAddress) return false;

    // 2. Verify Cryptographic Signature
    final sig = Signature.fromASN1Hex(signatureAsn1Hex);
    return CryptoService.verifySignature(pubKey, txDataToSign, sig);
  }

  bool get isCoinbase =>
      senderAddress == 'SYSTEM' || senderAddress == 'COINBASE';

  /// Factory for Coinbase Transaction
  factory Transaction.coinbase(String minerAddress, double reward) {
    final tx = Transaction(
      txId: '',
      senderAddress: 'COINBASE',
      senderPublicKeyHex: '00',
      receiverAddress: minerAddress,
      amount: reward,
      fee: 0,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    tx.calculateTxId();
    return tx;
  }
}
