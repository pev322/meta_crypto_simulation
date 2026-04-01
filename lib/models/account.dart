import 'package:elliptic/elliptic.dart';
import '../services/crypto_service.dart';

class Account {
  final String name;
  final String privateKeyHex;
  final String publicKeyHex;
  final String address;

  Account({
    required this.name,
    required this.privateKeyHex,
    required this.publicKeyHex,
    required this.address,
  });

  factory Account.generate(String name) {
    final privKey = CryptoService.generatePrivateKey();
    final pubKeyHex = privKey.publicKey.toHex();
    final address = CryptoService.generateAddress(privKey.publicKey);

    return Account(
      name: name,
      privateKeyHex: privKey.toHex(),
      publicKeyHex: pubKeyHex,
      address: address,
    );
  }

  PrivateKey get privateKey {
    return PrivateKey.fromHex(CryptoService.ec, privateKeyHex);
  }

  PublicKey get publicKey {
    return PublicKey.fromHex(CryptoService.ec, publicKeyHex);
  }
}
