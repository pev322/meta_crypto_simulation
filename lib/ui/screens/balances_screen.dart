import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/blockchain_provider.dart';
import 'package:flutter/services.dart';
import '../../providers/wallet_provider.dart';

class BalancesScreen extends StatelessWidget {
  const BalancesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var blockProv = context.watch<BlockchainProvider>();
    var userAccs = context.watch<WalletProvider>().userAccounts;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'User Balances',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text('Tracking known addresses on the blockchain.'),
          const SizedBox(height: 24),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: SingleChildScrollView(
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(const Color(0xFF27272A).withOpacity(0.5)),
                        columns: const [
                          DataColumn(label: Text('Type')),
                          DataColumn(label: Text('Name')),
                          DataColumn(label: Text('Address')),
                          DataColumn(label: Text('Balance (MC)'), numeric: true),
                        ],
                        rows: [
                          ...userAccs.map(
                            (acc) => DataRow(
                              cells: [
                                const DataCell(
                                  Icon(Icons.person, color: Colors.amberAccent),
                                ),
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
                                  Text(
                                    '${blockProv.getBalance(acc.address)} MC',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.tealAccent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Show system balances if any
                          ...blockProv.balances.entries
                              .where(
                                (e) =>
                                    !userAccs.any((u) => u.address == e.key) &&
                                    e.key != 'COINBASE',
                              )
                              .map(
                                (e) => DataRow(
                                  cells: [
                                    const DataCell(
                                      Icon(Icons.smart_toy, color: Colors.blueAccent),
                                    ),
                                    const DataCell(Text('Bot Node')),
                                    DataCell(
                                      InkWell(
                                        onTap: () {
                                          Clipboard.setData(ClipboardData(text: e.key));
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Address copied to clipboard')),
                                          );
                                        },
                                        child: Tooltip(
                                          message: 'Tap to copy address',
                                          child: Text(
                                            e.key.substring(0, 16) + '...',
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
                                      Text(
                                        '${e.value} MC',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.tealAccent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
