import 'package:flutter/material.dart';
import 'screens/basics_screen.dart';
import 'screens/accounts_screen.dart';
import 'screens/transfer_screen.dart';
import 'screens/mempool_screen.dart';
import 'screens/mining_screen.dart';
import 'screens/explorer_screen.dart';
import 'screens/balances_screen.dart';
import 'screens/consensus_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/wallet_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    // Core Wallet Features
    const TransferScreen(),
    const BalancesScreen(),
    const MiningScreen(),
    const ExplorerScreen(),
    const AccountsScreen(),
    // Educational Tools
    const BasicsScreen(),
    const MempoolScreen(),
    const ConsensusScreen(),
  ];

  final List<String> _titles = [
    'Wallet Dashboard',
    'Network Balances',
    'Mining (Proof of Work)',
    'Blockchain Explorer',
    'Accounts (Wallets)',
    'Basics (Hashing)',
    'Mempool (Pending Txs)',
    'Consensus & Chain Internals',
  ];

  @override
  Widget build(BuildContext context) {
    var walletProv = context.watch<WalletProvider>();
    var activeWallet = walletProv.activeWallet;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFF27272A))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.currency_bitcoin,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    activeWallet?.name ?? 'Wallet Sim',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (activeWallet != null)
                    Text(
                      '${activeWallet.address.substring(0, 16)}...',
                      style: const TextStyle(
                        color: Color(0xFFA1A1AA),
                        fontSize: 13,
                        fontFamily: 'monospace',
                      ),
                    ),
                ],
              ),
            ),
            // CORE WALLET
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text('WALLET & NETWORK', style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ),
            _buildDrawerItem(0, Icons.send, _titles[0]),
            _buildDrawerItem(1, Icons.attach_money, _titles[1]),
            _buildDrawerItem(2, Icons.build, _titles[2]),
            _buildDrawerItem(3, Icons.explore, _titles[3]),
            _buildDrawerItem(4, Icons.account_balance_wallet, _titles[4]),
            
            // EDUCATIONAL
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text('EDUCATIONAL TOOLS', style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ),
            _buildDrawerItem(5, Icons.lock_outline, _titles[5]),
            _buildDrawerItem(6, Icons.list_alt, _titles[6]),
            _buildDrawerItem(7, Icons.group_work, _titles[7]),
            const Divider(color: Colors.white24),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Logout / Lock Wallet',
                style: TextStyle(color: Colors.redAccent),
              ),
              onTap: () {
                walletProv.logout();
                Navigator.pop(context); // Close drawer
                setState(() => _selectedIndex = 0); // Reset UI context
              },
            ),
          ],
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _screens[_selectedIndex],
      ),
    );
  }

  Widget _buildDrawerItem(int index, IconData icon, String title) {
    bool isSelected = _selectedIndex == index;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? Colors.white : const Color(0xFFA1A1AA),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFFA1A1AA),
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: const Color(0xFF27272A).withOpacity(0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
        Navigator.pop(context); // Close drawer
      },
    );
  }
}
