# MetaCoin Blockchain Simulator

A professional-grade, mobile-responsive Flutter application that simulates a complete Proof-of-Work (PoW) cryptocurrency ecosystem. It operates entirely locally, making it an exceptional pedagogical tool for understanding how blockchain mechanics, mining incentives, and wallet interfaces function under the hood.

## 🚀 Key Features

### 🏦 Unified Wallet Dashboard
- **Modern UI**: Features a clean, dark-minimalist "shadcn" aesthetic with smooth interactions.
- **Dynamic Balances**: Your "Available Balance" dynamically updates as you send transactions to the mempool, subtracting pending outputs and fees before the block is even mined.
- **Adaptive Transfer Form**: Input fields feature smart dropdowns that actively scan the network for known peer addresses to auto-fill recipients.
- **Fee Intelligence**: Analyzes the mempool in real-time. Automatically warns you if your fee falls below the top 5 cutoff, and provides an "Auto-Pick" magic wand to set a competitive miner fee.
- **Transaction History**: Merged view distinguishing Mempool pending status versus Confirmed status on the chain.

### ⛏ Interactive Mining (Proof-of-Work)
- **Hash Visualization**: Watch nonces iterate and hashes generate in real-time.
- **Manual Mempool Selection**: Miners have total autonomy. You can hand-pick which pending transactions to include in your candidate block via interactive checkboxes.
- **Block Size Limits**: Hard limits of 5 transactions per block enforce a competitive fee market.
- **Auto-Pick Highest Fees**: One-click sorting logic that fills the block size capacity with the most profitable transactions currently in the mempool.
- **Empty Blocks**: Mining empty blocks is strictly forbidden if user traffic exists, but seamlessly allowed if the network is totally quiet.

### 🤖 Autonomous Network Simulation
- **Bot Traffic Engine**: Toggable setting that generates 9 autonomous bots simulating heavy P2P network trading.
- **Genesis Pre-mine**: The initial network starts at Block 0 with 10,000 MC cleanly minted directly to the Genesis Bot.
- **Halving Protocol**: The overall block reward (`50.0 MC`) mathematically halves every 2 blocks precisely mirroring deflationary systems like Bitcoin.

### 🏗 Architecture & Transparency
- **Crypto Integration**: Employs real secp256k1 Elliptic Curve Digital Signature Algorithm (ECDSA) to securely sign transaction payloads using private keys.
- **Mempool Explorer**: Easily inspect all pending payloads waiting inside the node network.
- **Blockchain Explorer**: Read through immutable blocks detailing Merkel roots, hashed headers, mining nodes, and nested arrays of historical transactions.
- **Accounts & Balances**: Globally accessible directories featuring easy "Tap-to-Copy" interactions for public addresses.


## 🛠 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version 3.19.0 or higher)
- Dart SDK (version 3.0.0 or higher)

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd meta_crypto_simulation
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Launch on macOS / iOS / Android / Web:
   ```bash
   flutter run
   ```

## 📚 Educational Workflow

*If using the app to learn how crypto networks function, try these steps:*

1. Open **Mining (Proof-of-Work)** and toggle "Simulate active network".
2. Wait a few moments to watch bot transactions flood the local **Mempool**.
3. Use the **Auto-Pick Highest Fees** button. Notice how it selects exactly 5 payloads prioritizing those with exorbitant fees.
4. Click **Start Mining**. Wait until the block is mathematically validated by a `00` leading hash.
5. Go to the **Wallet Dashboard** and try to send your newly earned MC reward to another test bot. Intentionally set a fee of `0.0`. 
6. Watch your new payload get stuck at the bottom of the mempool hierarchy until you override it with competitive fees. 

## 📂 Project Structure

```text
lib/
├── main.dart
├── models/
│   ├── account.dart (secp256k1 key generation)
│   ├── block.dart (PoW hashing, Merkle roots)
│   └── transaction.dart (Payload structure & ECDSA signature verification)
├── providers/
│   ├── blockchain_provider.dart (Core state, mempool, validation rules)
│   ├── mining_provider.dart (Background compute limits, hashing loops)
│   ├── network_provider.dart (Bot traffic, genesis mapping)
│   └── wallet_provider.dart (Local secure key storage)
└── ui/
    ├── home_screen.dart (Responsive side-drawer navigation)
    └── screens/
        ├── transfer_screen.dart (The primary Wallet UI logic)
        ├── mining_screen.dart (Interactive layout components)
        ├── mempool_screen.dart
        ├── explorer_screen.dart
        └── balances_screen.dart
```
