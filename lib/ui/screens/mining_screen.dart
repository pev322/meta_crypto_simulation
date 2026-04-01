import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/mining_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/blockchain_provider.dart';
import '../../providers/network_provider.dart';
import '../../models/account.dart';
import '../../models/transaction.dart';

class MiningScreen extends StatefulWidget {
  const MiningScreen({Key? key}) : super(key: key);

  @override
  State<MiningScreen> createState() => _MiningScreenState();
}

class _MiningScreenState extends State<MiningScreen> {
  Account? _selectedMiner;
  final Set<String> _selectedTxs = {};

  void _autoPickHighestFees(BlockchainProvider blockProv) {
    if (blockProv.mempool.isEmpty) return;
    
    var sortedPool = List<Transaction>.from(blockProv.mempool);
    sortedPool.sort((a, b) => b.fee.compareTo(a.fee));

    setState(() {
      _selectedTxs.clear();
      for (var tx in sortedPool.take(blockProv.blockTxLimit)) {
        _selectedTxs.add(tx.txId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var miningProv = context.watch<MiningProvider>();
    var blockProv = context.watch<BlockchainProvider>();
    var netProv = context.watch<NetworkProvider>();
    var accounts = context.watch<WalletProvider>().userAccounts;

    // Clean up selected txs in case some were mined externally
    _selectedTxs.retainWhere((id) => blockProv.mempool.any((t) => t.txId == id));

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 16,
            children: [
              const Text(
                'Mining (Proof of Work)',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Simulate active network (Bots)'),
                  Switch(
                    value: netProv.botsActive,
                    activeColor: Colors.tealAccent,
                    onChanged: (val) {
                      netProv.toggleBots(val);
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                bool isMobile = constraints.maxWidth < 800;

                Widget miningControls = Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Block Generation Config', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Text('Current Difficulty: ${blockProv.difficulty} zeroes', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Block Height: #${blockProv.chain.length}'),
                      Text('Miner Reward: ${blockProv.blockReward} MC'),
                      const SizedBox(height: 24),
                      DropdownButtonFormField<Account>(
                        isExpanded: true,
                        value: _selectedMiner,
                        hint: const Text('Select Wallet to Receive Rewards'),
                        items: accounts.map((acc) {
                          return DropdownMenuItem(
                            value: acc,
                            child: Text(
                              '${acc.name} (${acc.address.substring(0, 10)}...)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: miningProv.isMining ? null : (acc) => setState(() => _selectedMiner = acc),
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.black26,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: (!miningProv.isMining && _selectedMiner != null && (_selectedTxs.isNotEmpty || blockProv.mempool.isEmpty))
                                  ? () => miningProv.startMining(_selectedMiner!.address, selectedTxIds: _selectedTxs)
                                  : null,
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Start Mining'),
                              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 20)),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: miningProv.isMining ? () => miningProv.stopMining() : null,
                              icon: const Icon(Icons.stop),
                              label: const Text('Stop'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 20),
                                backgroundColor: Colors.redAccent.withOpacity(0.8),
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 32),
                      if (miningProv.isMining) ...[
                        const Center(child: CircularProgressIndicator(color: Colors.tealAccent)),
                        const SizedBox(height: 24),
                        Center(
                          child: Text(
                            'Speed: ${miningProv.hashesPerSecond} H/s',
                            style: const TextStyle(fontSize: 20, color: Colors.tealAccent, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text('Trying Nonce:', style: TextStyle(color: Colors.grey)),
                        Text('${miningProv.currentNonce}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        const Text('Current Hash:', style: TextStyle(color: Colors.grey)),
                        Text(
                          miningProv.currentHash,
                          style: const TextStyle(fontSize: 16, fontFamily: 'monospace', color: Colors.amberAccent),
                        ),
                      ] else if (miningProv.currentHash.isNotEmpty) ...[
                        const Center(
                          child: Text(
                            'Mining Stopped or Block Found!',
                            style: TextStyle(fontSize: 20, color: Colors.greenAccent, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text('Final Nonce: ${miningProv.currentNonce}'),
                        Text('Final Hash: ${miningProv.currentHash}', style: const TextStyle(fontFamily: 'monospace')),
                      ],
                    ],
                  ),
                ),
              );

              Widget mempoolSelection = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Transactions (${_selectedTxs.length}/${blockProv.blockTxLimit})',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.auto_awesome, size: 16),
                        label: const Text('Auto-Pick Highest Fees'),
                        onPressed: (miningProv.isMining || blockProv.mempool.isEmpty) 
                          ? null 
                          : () => _autoPickHighestFees(blockProv),
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (isMobile)
                    blockProv.mempool.isEmpty
                      ? const Center(child: Padding(padding: EdgeInsets.all(24.0), child: Text('Mempool is empty. No pending transactions to include.', style: TextStyle(color: Colors.white54), textAlign: TextAlign.center)))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: blockProv.mempool.length,
                          itemBuilder: (context, index) {
                            var tx = blockProv.mempool[index];
                            bool isSelected = _selectedTxs.contains(tx.txId);
                            
                            return Card(
                              color: isSelected ? Colors.teal.withOpacity(0.1) : const Color(0xFF27272A).withOpacity(0.5),
                              margin: const EdgeInsets.only(bottom: 8),
                              child: CheckboxListTile(
                                activeColor: Colors.tealAccent,
                                title: Text('TX: ${tx.txId.substring(0, 12)}...'),
                                subtitle: Text(
                                  'Amount: ${tx.amount.toStringAsFixed(2)} MC  |  Fee: ${tx.fee.toStringAsFixed(2)} MC',
                                  style: TextStyle(color: isSelected ? Colors.tealAccent : Colors.orangeAccent),
                                ),
                                value: isSelected,
                                onChanged: miningProv.isMining ? null : (bool? value) {
                                  setState(() {
                                    if (value == true) {
                                      if (_selectedTxs.length < blockProv.blockTxLimit) {
                                        _selectedTxs.add(tx.txId);
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Block size limit reached (${blockProv.blockTxLimit} txs max)'),
                                            behavior: SnackBarBehavior.floating,
                                            backgroundColor: Colors.redAccent,
                                          )
                                        );
                                      }
                                    } else {
                                      _selectedTxs.remove(tx.txId);
                                    }
                                  });
                                },
                              ),
                            );
                          },
                        )
                  else
                    Expanded(
                      child: blockProv.mempool.isEmpty
                        ? const Center(child: Text('Mempool is empty. No pending transactions to include.', style: TextStyle(color: Colors.white54), textAlign: TextAlign.center))
                        : ListView.builder(
                            itemCount: blockProv.mempool.length,
                            itemBuilder: (context, index) {
                              var tx = blockProv.mempool[index];
                              bool isSelected = _selectedTxs.contains(tx.txId);
                              
                              return Card(
                                color: isSelected ? Colors.teal.withOpacity(0.1) : const Color(0xFF27272A).withOpacity(0.5),
                                margin: const EdgeInsets.only(bottom: 8),
                                child: CheckboxListTile(
                                  activeColor: Colors.tealAccent,
                                  title: Text('TX: ${tx.txId.substring(0, 12)}...'),
                                  subtitle: Text(
                                    'Amount: ${tx.amount.toStringAsFixed(2)} MC  |  Fee: ${tx.fee.toStringAsFixed(2)} MC',
                                    style: TextStyle(color: isSelected ? Colors.tealAccent : Colors.orangeAccent),
                                  ),
                                  value: isSelected,
                                  onChanged: miningProv.isMining ? null : (bool? value) {
                                    setState(() {
                                      if (value == true) {
                                        if (_selectedTxs.length < blockProv.blockTxLimit) {
                                          _selectedTxs.add(tx.txId);
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('Block size limit reached (${blockProv.blockTxLimit} txs max)'),
                                              behavior: SnackBarBehavior.floating,
                                              backgroundColor: Colors.redAccent,
                                            )
                                          );
                                        }
                                      } else {
                                        _selectedTxs.remove(tx.txId);
                                      }
                                    });
                                  },
                                ),
                              );
                            },
                          ),
                    ),
                ],
              );

              if (isMobile) {
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      miningControls,
                      const SizedBox(height: 32),
                      mempoolSelection,
                    ],
                  ),
                );
              } else {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: SingleChildScrollView(child: miningControls)),
                    const SizedBox(width: 32),
                    Expanded(flex: 3, child: mempoolSelection),
                  ],
                );
              }
            },
          ),
          )
        ],
      ),
    );
  }
}
