import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/blockchain_provider.dart';

class ExplorerScreen extends StatelessWidget {
  const ExplorerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var chain = context.watch<BlockchainProvider>().chain;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Blockchain Explorer',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: chain.length,
              itemBuilder: (context, index) {
                var block = chain[chain.length - 1 - index]; // Reverse order
                var dtime = DateTime.fromMillisecondsSinceEpoch(
                  block.timestamp,
                );

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  color: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: block.index == 0
                          ? Colors.amberAccent
                          : Colors.transparent,
                    ),
                  ),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepPurpleAccent,
                      child: Text(
                        '${block.index}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      'Block Hash: ${block.hash.isNotEmpty ? block.hash.substring(0, 16) + '...' : 'Genesis'}',
                    ),
                    subtitle: Text(
                      '${block.transactions.length} Transactions  •  $dtime',
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoRow('Full Hash', block.hash),
                            _buildInfoRow('Previous Hash', block.previousHash),
                            _buildInfoRow('Merkle Root', block.merkleRoot),
                            _buildInfoRow('Nonce', '${block.nonce}'),
                            const Divider(color: Colors.grey),
                            const Text(
                              'Transactions:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            if (block.transactions.isEmpty)
                              const Text('No transactions'),
                            for (var tx in block.transactions)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Text(
                                  '- ${tx.isCoinbase ? "COINBASE" : tx.senderAddress.substring(0, 8)} -> ${tx.receiverAddress.substring(0, 8)} : ${tx.amount} MC',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: SelectableText(
              value.isEmpty ? 'N/A' : value,
              style: const TextStyle(
                fontFamily: 'monospace',
                color: Colors.tealAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
