# Projet Master Metaverse : Blockchain Studio – Simulation d'une blockchain Proof-of-Work

---

## 1. Objectif du projet

Le projet consiste à développer une application interactive permettant de simuler le fonctionnement d'une blockchain.

L'application doit permettre de comprendre et manipuler les concepts fondamentaux :

- cryptographie
- signatures
- transactions
- mempool
- création de blocs
- minage Proof-of-Work
- merkle tree
- consensus réseau
- calcul des soldes
- visualisation de la blockchain

L'objectif est pédagogique : illustrer les mécanismes réels d'une blockchain de manière interactive.

---

## 2. Fonctionnalités obligatoires

### 2.1 Interface générale

L'application doit proposer une interface organisée en plusieurs sections (pages ou onglets) :

1. Basics
2. Accounts
3. Mempool
4. Mining
5. Blockchain Explorer
6. Balances
7. Consensus
8. Chain Internals

L'utilisateur doit pouvoir naviguer facilement entre ces sections.

### 2.2 Tableau de bord (statistiques blockchain)

L'application doit afficher des indicateurs globaux :

- difficulté actuelle
- temps moyen de création des blocs
- nombre total de blocs
- quantité totale de monnaie créée (total supply)

Ces valeurs doivent être mises à jour après chaque bloc validé.

### 2.3 Démonstration de hachage

L'application doit permettre :

- de saisir un texte
- de calculer son hash cryptographique

Le résultat doit être affiché.

**Objectif pédagogique :** montrer que :
- une modification minime du texte change totalement le hash.

### 2.4 Gestion des comptes

L'utilisateur doit pouvoir créer un compte avec :

- un nom
- une clé publique
- une clé privée

Les comptes créés doivent apparaître dans un tableau affichant :

- nom
- clé publique
- clé privée

Ces comptes représentent les utilisateurs de la blockchain.

### 2.5 Signature et vérification

L'application doit permettre :

**Signature**
- choisir un compte
- écrire un message
- générer une signature

**Vérification**

L'utilisateur peut fournir :
- une clé publique
- un message
- une signature

Le système doit indiquer si la signature est :
- valide
- invalide

### 2.6 Création de transactions

L'utilisateur doit pouvoir créer une transaction avec :

- adresse expéditeur
- adresse destinataire
- montant
- frais de transaction

Les adresses doivent pouvoir être :
- sélectionnées depuis les comptes existants
- saisies manuellement

Si la transaction provient d'un compte existant, elle doit être signée.

### 2.7 Mempool (pool de transactions)

Les transactions créées doivent être placées dans un mempool.

Le mempool représente les transactions en attente d'être incluses dans un bloc.

Le mempool doit :
- afficher les transactions
- permettre de supprimer une transaction
- permettre de sélectionner une transaction pour un bloc

Les transactions doivent être triées par frais décroissants.

### 2.8 Construction d'un bloc candidat

L'application doit construire un bloc candidat contenant :

- index du bloc
- hash du bloc précédent
- liste des transactions
- merkle root
- nonce
- hash du bloc

Chaque bloc doit contenir une transaction spéciale appelée **coinbase transaction**.

Cette transaction :
- crée la récompense du mineur.

### 2.9 Minage Proof-of-Work

Le minage consiste à trouver un nonce tel que :

```
hash(block) satisfait la difficulté
```

La difficulté peut être définie par exemple comme :
> hash commence par N zéros

Le système doit afficher :
- le nonce en cours
- la progression du minage
- le hash final trouvé

L'utilisateur doit pouvoir :
- démarrer le minage
- arrêter le minage

### 2.10 Consensus réseau simulé

Une fois un bloc miné, il doit être envoyé à plusieurs nœuds du réseau.

Simuler 10 nœuds par exemple qui valident le bloc.

Chaque nœud doit vérifier :

1. validité du hash
2. validité du merkle root
3. validité des signatures
4. absence de dépenses supérieures au solde

Chaque nœud doit afficher :
- **accepté**
- **rejeté** (avec la raison)

Le bloc est ajouté à la chaîne si la majorité des nœuds l'accepte.

### 2.11 Explorateur de blockchain

L'application doit afficher la chaîne de blocs.

Chaque bloc doit afficher :
- index
- hash
- nombre de transactions

En cliquant sur un bloc, afficher :
- hash complet
- mineur
- transactions
- timestamp

### 2.12 Calcul des soldes

L'application doit recalculer les soldes à partir des transactions de la blockchain.

Pour chaque transaction :

| Rôle | Opération |
|------|-----------|
| expéditeur | `balance -= amount + fee` |
| destinataire | `balance += amount` |
| coinbase | `balance += reward` |

Les soldes doivent être affichés dans un tableau :
- adresse
- balance

### 2.13 Données internes de la chaîne

Afficher les données complètes des blocs au format brut :

- index
- previous hash
- nonce
- merkle root
- transactions
- hash
- timestamp

---

## 3. Contraintes fonctionnelles

Le système doit empêcher :

- une transaction dépassant le solde
- une signature invalide
- une transaction mal formée

Les données doivent rester cohérentes.

---

## 4. Améliorations possibles (bonus)

Les étudiants peuvent implémenter des améliorations pour se rapprocher du fonctionnement réel des blockchains.

### 4.1 Modèle UTXO réel

Implémenter un modèle UTXO :

Chaque transaction possède :
- **inputs**
- **outputs**

Les inputs référencent des sorties précédentes. Une sortie ne peut être dépensée qu'une seule fois.

### 4.2 Structure réelle des transactions

Ajouter dans une transaction :
- txid
- timestamp
- version
- inputs
- outputs

### 4.3 Calcul réel d'adresse

Au lieu d'utiliser la clé publique directement, calculer une adresse :

```
address = hash(public_key)
```
ou
```
address = RIPEMD160(SHA256(public_key))
```

### 4.4 Sélection automatique des transactions

Les mineurs sélectionnent les transactions selon :

```
fee / taille
```

et non uniquement les frais.

### 4.5 Limite de taille de bloc

Ajouter une contrainte :

```
max_block_size
```

Les transactions sont incluses jusqu'à atteindre cette limite.

### 4.6 Ajout des frais au mineur

La récompense du mineur devient :

```
reward + somme_des_fees
```

### 4.7 Propagation réseau simulée

Simuler un réseau où :
- les transactions se propagent entre nœuds
- les blocs se propagent avec délai

### 4.8 Fork de blockchain

Simuler le cas où deux blocs sont créés en même temps.

Appliquer la règle : **Longest chain rule** — la chaîne la plus longue devient la chaîne principale.

### 4.9 Halving

Implémenter une réduction de la récompense :

```
reward = reward / 2
```

tous les N blocs.

### 4.10 Simulation de puissance de minage

Chaque mineur peut avoir une puissance de calcul différente.

Exemple :
- Miner A : 50 %
- Miner B : 30 %
- Miner C : 20 %

### 4.11 Visualisation du Merkle Tree

Afficher graphiquement le calcul du Merkle Tree à partir des transactions.

### 4.12 Explorer blockchain avancé

Permettre la recherche par :
- hash de bloc
- hash de transaction
- adresse

### 4.13 Simulation d'attaques

Ajouter des scénarios pédagogiques :

- **Attaque 51 %** — un mineur contrôle la majorité de la puissance de calcul.
- **Double spending** — deux transactions tentent de dépenser la même sortie.

### 4.14 Wallet utilisateur

Afficher pour chaque compte :
- adresse
- balance
- transactions envoyées
- transactions reçues

### 4.15 Persistance

Permettre de :
- sauvegarder la blockchain
- charger une blockchain existante

### 4.16 Mode pédagogique

Ajouter un mode step-by-step illustrant :

1. création transaction
2. signature
3. mempool
4. minage
5. consensus
6. ajout du bloc

---

> Vous êtes encouragés à faire preuve de créativité et vous pouvez ajouter toute fonctionnalité ou amélioration que vous jugez pertinente afin d'enrichir le projet et de vous rapprocher davantage du fonctionnement réel des blockchains.

---

## 5. Résultat attendu

À la fin du projet, l'application doit permettre de :

- créer des comptes
- signer des transactions
- ajouter des transactions au mempool
- miner des blocs
- simuler un consensus réseau
- explorer la blockchain
- visualiser les soldes
- comprendre le fonctionnement global d'une blockchain
