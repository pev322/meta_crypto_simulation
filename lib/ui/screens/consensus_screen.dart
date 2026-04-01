import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/network_provider.dart';
import '../../providers/blockchain_provider.dart';
import '../../models/block.dart';

class ConsensusScreen extends StatefulWidget {
  const ConsensusScreen({Key? key}) : super(key: key);

  @override
  State<ConsensusScreen> createState() => _ConsensusScreenState();
}

class _ConsensusScreenState extends State<ConsensusScreen> {
  List<Map<String, dynamic>> _lastConsensusResult = [];
  Block? _candidate;

  void _runConsensusSim() {
    var blockProv = context.read<BlockchainProvider>();
    var netProv = context.read<NetworkProvider>();

    // Create a temporary candidate block to simulate voting
    _candidate = blockProv.createCandidateBlock('TEST_MINER');
    // Mine just for test to make hash valid naturally
    _candidate!.mine(blockProv.difficulty);

    setState(() {
      _lastConsensusResult = netProv.simulateConsensus(_candidate!);
    });
  }

  void _runConsensusSimTampered() {
    var blockProv = context.read<BlockchainProvider>();
    var netProv = context.read<NetworkProvider>();

    _candidate = blockProv.createCandidateBlock('TEST_MINER');
    // Don't mine it properly - or tamper the hash
    _candidate!.hash = 'TAMPERED_INVALID_HASH_1234';

    setState(() {
      _lastConsensusResult = netProv.simulateConsensus(_candidate!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Network Consensus',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text(
            'Simulate the voting process of 10 nodes reviewing a candidate block.',
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _runConsensusSim,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Simulate Valid Block Proposal'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _runConsensusSimTampered,
                  icon: const Icon(Icons.cancel),
                  label: const Text(
                    'Simulate Invalid (Tampered) Block Proposal',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_candidate != null) ...[
            Text(
              'Voting on Block Index: ${_candidate!.index}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              'Candidate Hash: ${_candidate!.hash}',
              style: const TextStyle(
                fontFamily: 'monospace',
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Expanded(
            child: _lastConsensusResult.isEmpty
                ? const Center(
                    child: Text(
                      'Press a button above to run consensus simulation',
                    ),
                  )
                : ListView.builder(
                    itemCount: _lastConsensusResult.length,
                    itemBuilder: (context, index) {
                      var vote = _lastConsensusResult[index];
                      bool approved = vote['approved'];
                      return Card(
                        color: approved
                            ? Colors.teal.withOpacity(0.2)
                            : Colors.red.withOpacity(0.2),
                        child: ListTile(
                          leading: Icon(
                            approved ? Icons.thumb_up : Icons.thumb_down,
                            color: approved
                                ? Colors.tealAccent
                                : Colors.redAccent,
                          ),
                          title: Text(vote['node']),
                          subtitle: Text(vote['reason']),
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
