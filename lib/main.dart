import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/blockchain_provider.dart';
import 'providers/mining_provider.dart';
import 'providers/network_provider.dart';
import 'providers/wallet_provider.dart';

import 'ui/home_screen.dart';
import 'ui/screens/welcome_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => BlockchainProvider()),
        ChangeNotifierProxyProvider<BlockchainProvider, MiningProvider>(
          create: (context) =>
              MiningProvider(context.read<BlockchainProvider>()),
          update: (_, blockchain, mining) =>
              mining ?? MiningProvider(blockchain),
        ),
        ChangeNotifierProxyProvider<BlockchainProvider, NetworkProvider>(
          create: (context) =>
              NetworkProvider(context.read<BlockchainProvider>()),
          update: (_, blockchain, network) =>
              network ?? NetworkProvider(blockchain),
        ),
      ],
      child: const MetaCryptoApp(),
    ),
  );
}

class MetaCryptoApp extends StatelessWidget {
  const MetaCryptoApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meta Crypto Simulation',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF09090B),
        colorScheme: const ColorScheme.dark(
          primary: Colors.white,
          onPrimary: Colors.black,
          surface: Color(0xFF09090B),
          onSurface: Colors.white,
          outline: Color(0xFF27272A),
          error: Color(0xFFEF4444),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF09090B),
          labelStyle: const TextStyle(color: Color(0xFFA1A1AA)),
          hintStyle: const TextStyle(color: Color(0xFFA1A1AA)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF27272A)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF27272A)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.white),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFF27272A)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFF27272A),
          thickness: 1,
        ),
      ),
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    var activeWallet = context.watch<WalletProvider>().activeWallet;
    if (activeWallet == null) {
      return const WelcomeScreen();
    }
    return const HomeScreen();
  }
}
