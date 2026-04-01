import 'package:flutter/material.dart';
import '../../services/crypto_service.dart';

class BasicsScreen extends StatefulWidget {
  const BasicsScreen({Key? key}) : super(key: key);

  @override
  State<BasicsScreen> createState() => _BasicsScreenState();
}

class _BasicsScreenState extends State<BasicsScreen> {
  final TextEditingController _controller = TextEditingController();
  String _hashResult = '';

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateHash);
    _updateHash();
  }

  void _updateHash() {
    setState(() {
      _hashResult = CryptoService.sha256Hash(_controller.text);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'SHA-256 Hashing',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text(
            'As you type, the cryptographic hash updates in real-time. Notice how a tiny change alters the output completely. This is the avalanche effect.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _controller,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Enter text here...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: const Color(0xFF09090B),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Hash Output:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF27272A).withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF27272A)),
            ),
            child: Text(
              _hashResult,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
