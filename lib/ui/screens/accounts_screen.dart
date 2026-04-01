import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../providers/wallet_provider.dart';
import '../../models/account.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({Key? key}) : super(key: key);

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  final TextEditingController _nameController = TextEditingController();

  void _createAccount() {
    if (_nameController.text.isNotEmpty) {
      context.read<WalletProvider>().createAccount(_nameController.text);
      _nameController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    var accounts = context.watch<WalletProvider>().userAccounts;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          _buildAccountForm(),
          const SizedBox(height: 32),
          Expanded(
            child: _buildAccountsTable(context, accounts),
          ),
        ],
      ),
    );
  }

  // --- MODULAR WIDGET BUILDERS ---

  Widget _buildHeader() {
    return const Text(
      'Accounts & Wallets',
      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildAccountForm() {
    return LayoutBuilder(
      builder: (context, constraints) {
        Widget txField = TextField(
          controller: _nameController,
          decoration: InputDecoration(
            hintText: 'Enter Account Name',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.black26,
          ),
        );

        Widget btn = ElevatedButton.icon(
          onPressed: _createAccount,
          icon: const Icon(Icons.add),
          label: const Text('Generate ECDSA Keys'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        if (constraints.maxWidth < 600) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              txField,
              const SizedBox(height: 16),
              btn,
            ],
          );
        } else {
          return Row(
            children: [
              Expanded(child: txField),
              const SizedBox(width: 16),
              btn,
            ],
          );
        }
      },
    );
  }

  Widget _buildAccountsTable(BuildContext context, List<Account> accounts) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: SingleChildScrollView(
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFF27272A).withOpacity(0.5)),
                columnSpacing: 24,
                columns: const [
                  DataColumn(label: Text('Name')),
                  DataColumn(label: Text('Address')),
                  DataColumn(label: Text('Public Key (Hex)')),
                  DataColumn(label: Text('Private Key (Secret)')),
                ],
                rows: accounts.map((acc) => _buildDataRow(context, acc)).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  DataRow _buildDataRow(BuildContext context, Account acc) {
    return DataRow(
      cells: [
        DataCell(
          Text(
            acc.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        DataCell(
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: acc.address));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Address copied to clipboard')),
              );
            },
            child: Tooltip(
              message: 'Tap to copy address',
              child: Text(
                acc.address.substring(0, 16) + '...',
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
        DataCell(
          SelectableText(
            acc.publicKeyHex.substring(0, 16) + '...',
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ),
        DataCell(
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: acc.privateKeyHex));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Private Key copied to clipboard! Keep it secret.'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            child: Tooltip(
              message: 'Tap to copy PRIVATE KEY',
              child: Text(
                '*********' +
                    acc.privateKeyHex.substring(
                      acc.privateKeyHex.length - 8,
                    ),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: Colors.redAccent,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
