import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/blockchain_provider.dart';
import '../../models/transaction.dart';

class MempoolScreen extends StatelessWidget {
  const MempoolScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var mempool = context.watch<BlockchainProvider>().mempool;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Mempool (Pending)',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              Chip(label: Text('${mempool.length} TXs')),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Transactions wait here to be picked up by blocks. They are sorted by fee descending to simulate real miner selection behavior.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: mempool.isEmpty
                ? const Center(
                    child: Text(
                      'Mempool is empty.',
                      style: TextStyle(color: Colors.grey, fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    itemCount: mempool.length,
                    itemBuilder: (context, index) {
                      Transaction tx = mempool[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const Icon(
                            Icons.change_circle,
                            color: Colors.white,
                          ),
                          title: Text('TXID: ${tx.txId}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('From: ${tx.senderAddress}'),
                              Text('To: ${tx.receiverAddress}'),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${tx.amount.toStringAsFixed(2)} MC',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.tealAccent,
                                ),
                              ),
                              Text(
                                'Fee: ${tx.fee}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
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
