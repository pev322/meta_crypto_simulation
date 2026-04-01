import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/account.dart';
import '../../models/transaction.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/blockchain_provider.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({Key? key}) : super(key: key);

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final TextEditingController _receiverController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _feeController = TextEditingController(text: '0.5'); // Auto-fee

  String _message = '';

  void _signAndSend(Account activeWallet) {
    double? amount = double.tryParse(_amountController.text);
    double? fee = double.tryParse(_feeController.text);

    if (amount == null || fee == null || amount <= 0 || fee < 0) {
      setState(() => _message = 'Invalid amount or fee');
      return;
    }

    if (_receiverController.text.isEmpty) {
      setState(() => _message = 'Invalid receiver address');
      return;
    }

    Transaction tx = Transaction(
      txId: '',
      senderAddress: activeWallet.address,
      senderPublicKeyHex: activeWallet.publicKeyHex,
      receiverAddress: _receiverController.text,
      amount: amount,
      fee: fee,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    // Sign transaction
    tx.sign(activeWallet.privateKey);

    var blockchain = context.read<BlockchainProvider>();
    bool success = blockchain.addTransactionToMempool(tx);

    if (success) {
      setState(() {
        _message = 'Transaction Signed & Sent to Mempool! TXID: ${tx.txId}';
        _receiverController.clear();
        _amountController.clear();
        _feeController.text = '0.5'; // reset auto fee
      });
      FocusScope.of(context).unfocus();
    } else {
      setState(() => _message = 'Failed: Insufficient Funds or Invalid Data');
    }
  }

  Widget _buildTransferForm(BuildContext context, Account activeWallet) {
    var blockProv = context.watch<BlockchainProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Send MetaCoin', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        TextField(
          controller: _receiverController,
          decoration: InputDecoration(
            labelText: 'Receiver Address', 
            prefixIcon: const Icon(Icons.person_outline),
            suffixIcon: PopupMenuButton<String>(
              icon: const Icon(Icons.arrow_drop_down),
              tooltip: 'Select known address',
              onSelected: (String val) {
                setState(() {
                  _receiverController.text = val;
                });
              },
              itemBuilder: (context) {
                var knownAddrs = <String>{};
                for (var acc in context.read<WalletProvider>().userAccounts) {
                  if (acc.address != activeWallet.address) {
                    knownAddrs.add(acc.address);
                  }
                }
                for (var key in blockProv.balances.keys) {
                  if (key != activeWallet.address && key != 'COINBASE') {
                    knownAddrs.add(key);
                  }
                }
                return knownAddrs.map((addr) {
                  return PopupMenuItem<String>(
                    value: addr,
                    child: Text('${addr.substring(0, 16)}...'),
                  );
                }).toList();
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount (MC)'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 1,
              child: TextField(
                controller: _feeController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Miner Fee',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.auto_awesome, color: Colors.tealAccent, size: 20),
                    tooltip: 'Auto-calculate optimal fee',
                    onPressed: () {
                      var sortedPool = List<Transaction>.from(blockProv.mempool);
                      sortedPool.sort((a, b) => b.fee.compareTo(a.fee));
                      
                      double suggested = 0.5;
                      if (sortedPool.length >= blockProv.blockTxLimit) {
                        suggested = sortedPool[blockProv.blockTxLimit - 1].fee + 0.1;
                      }
                      _feeController.text = suggested.toStringAsFixed(2);
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _feeController,
          builder: (context, value, child) {
            double currentFeeInput = double.tryParse(value.text) ?? 0.0;
            
            var sortedPool = List<Transaction>.from(blockProv.mempool);
            sortedPool.sort((a, b) => b.fee.compareTo(a.fee));
            
            double cutoffFee = 0.5;
            if (sortedPool.length >= blockProv.blockTxLimit) {
              cutoffFee = sortedPool[blockProv.blockTxLimit - 1].fee;
            }

            bool isFeeLow = (sortedPool.length >= blockProv.blockTxLimit && currentFeeInput < cutoffFee);
            
            if (!isFeeLow) return const SizedBox.shrink();

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orangeAccent),
              ),
              child: Text(
                'Warning: Fee is below the top ${blockProv.blockTxLimit} cutoff ($cutoffFee MC). Your transaction might be delayed.',
                style: const TextStyle(color: Colors.orangeAccent, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            );
          },
        ),
        ElevatedButton.icon(
          onPressed: () => _signAndSend(activeWallet),
          icon: const Icon(Icons.send),
          label: const Text('Send Transaction'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 20),
          ),
        ),
        const SizedBox(height: 16),
        if (_message.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _message.contains('Failed') ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _message.contains('Failed') ? Colors.redAccent : Colors.tealAccent),
            ),
            child: Text(_message, style: const TextStyle(fontSize: 14), textAlign: TextAlign.center),
          ),
      ],
    );
  }

  Widget _buildHistoryList(List<Transaction> allRelevantTxs, BlockchainProvider blockProv, Account activeWallet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Recent History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        Expanded(
          child: allRelevantTxs.isEmpty
              ? const Center(child: Text('No transactions yet.', style: TextStyle(color: Color(0xFFA1A1AA))))
              : ListView.builder(
                  itemCount: allRelevantTxs.length,
                  itemBuilder: (ctx, i) {
                    var tx = allRelevantTxs[i];
                    bool isSender = tx.senderAddress == activeWallet.address;
                    
                    bool isPending = blockProv.mempool.any((mTx) => mTx.txId == tx.txId);

                    return Card(
                      color: const Color(0xFF27272A).withOpacity(0.3),
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          tx.isCoinbase ? Icons.monetization_on : (isSender ? Icons.arrow_outward : Icons.download),
                          color: tx.isCoinbase ? Colors.amberAccent : (isSender ? Colors.redAccent : Colors.greenAccent),
                        ),
                        title: Text(
                          tx.isCoinbase ? 'Mined Reward' : (isSender ? 'Sent MC' : 'Received MC'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          (isPending ? 'Pending in Mempool' : 'Confirmed') + 
                          (!tx.isCoinbase ? ' (Fee: ${tx.fee.toStringAsFixed(2)})' : ''),
                          style: TextStyle(color: isPending ? Colors.orangeAccent : Colors.greenAccent, fontSize: 12),
                        ),
                        trailing: Text(
                          '${isSender ? '-' : '+'}${isSender ? (tx.amount + tx.fee).toStringAsFixed(2) : tx.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isSender ? Colors.white : Colors.greenAccent,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    var walletProv = context.watch<WalletProvider>();
    var blockProv = context.watch<BlockchainProvider>();
    var activeWallet = walletProv.activeWallet;

    if (activeWallet == null) {
      return const Center(child: Text('No active wallet.'));
    }

    double currentBalance = blockProv.getBalance(activeWallet.address);
    double pendingDeductions = 0.0;
    for (var tx in blockProv.mempool) {
      if (tx.senderAddress == activeWallet.address) {
        pendingDeductions += tx.amount + tx.fee;
      }
    }
    double availableBalance = currentBalance - pendingDeductions;

    List<Transaction> allRelevantTxs = [];
    for (var block in blockProv.chain) {
      for (var tx in block.transactions) {
        if (tx.senderAddress == activeWallet.address || tx.receiverAddress == activeWallet.address) {
          allRelevantTxs.add(tx);
        }
      }
    }
    for (var tx in blockProv.mempool) {
      if (tx.senderAddress == activeWallet.address || tx.receiverAddress == activeWallet.address) {
        allRelevantTxs.add(tx);
      }
    }

    allRelevantTxs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Dashboard Hero
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            color: const Color(0xFF27272A).withOpacity(0.5),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const Text('Available Balance', style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    '${availableBalance.toStringAsFixed(2)} MC',
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF09090B),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF27272A)),
                    ),
                    child: SelectableText(
                      activeWallet.address,
                      style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFA1A1AA), fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // 2. Transfer Form & History Container
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                bool isMobile = constraints.maxWidth < 800;

                Widget transferForm = _buildTransferForm(context, activeWallet);
                Widget historyList = _buildHistoryList(allRelevantTxs, blockProv, activeWallet);

                if (isMobile) {
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        transferForm,
                        const SizedBox(height: 32),
                        SizedBox(
                          height: 400, // Fixed height constraint for the inner scrolled list
                          child: historyList,
                        ),
                      ],
                    ),
                  );
                } else {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: transferForm),
                      const SizedBox(width: 32),
                      Expanded(child: historyList),
                    ],
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
