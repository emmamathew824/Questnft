# 🎮 QuestNFT - Play-to-Own Game Asset System

> 🏆 Complete quests, earn unique NFTs, and build your gaming legacy on the blockchain!

## 🌟 Overview

QuestNFT is a revolutionary play-to-own gaming system built on the Stacks blockchain. Players complete quests to earn unique NFT rewards that they truly own. Each quest completion grants experience points, levels up your character, and mints exclusive NFTs that can be traded in the built-in marketplace.

## ✨ Features

- 🎯 **Quest System**: Complete challenging quests to earn rewards
- 🏅 **NFT Rewards**: Each quest completion mints a unique NFT with custom metadata
- 📈 **Player Progression**: Level up and gain experience through gameplay
- 🛒 **Built-in Marketplace**: Trade your earned NFTs with other players
- 👑 **Rarity System**: NFTs come with different rarity levels and power ratings
- 🔒 **True Ownership**: All assets are stored as NFTs on the blockchain

## 🚀 Getting Started

### Prerequisites

- Clarinet CLI installed
- Stacks wallet (Hiro Wallet recommended)
- STX tokens for transactions

### Installation

1. Clone this repository
2. Navigate to the project directory
3. Deploy the contract using Clarinet

```bash
clarinet deploy
```

## 🎮 How to Play

### 1. 🎯 Complete Quests
- Browse available quests using `get-quest`
- Check your player level with `get-player-stats`
- Complete quests using `complete-quest` function
- Earn NFTs and experience automatically!

### 2. 📊 Track Progress
- Monitor your level, experience, and completed quests
- View your NFT collection and their metadata
- Check quest completion status

### 3. 💰 Trade NFTs
- List your NFTs for sale using `list-nft`
- Browse marketplace listings with `get-marketplace-listing`
- Purchase NFTs from other players using `buy-nft`
- Remove listings anytime with `unlist-nft`

## 🔧 Contract Functions

### 📖 Read-Only Functions
- `get-player-stats(player)` - View player level and experience
- `get-quest(quest-id)` - Get quest details and requirements
- `get-token-metadata(token-id)` - View NFT attributes and rarity
- `has-completed-quest(player, quest-id)` - Check completion status
- `get-marketplace-listing(token-id)` - View marketplace listings

### ✍️ Public Functions
- `complete-quest(quest-id)` - Complete a quest and earn NFT
- `list-nft(token-id, price, expiry)` - List NFT for sale
- `buy-nft(token-id)` - Purchase NFT from marketplace
- `transfer(token-id, sender, recipient)` - Transfer NFT ownership

### 👨‍💼 Admin Functions
- `create-quest(...)` - Create new quests (owner only)
- `toggle-quest-status(quest-id)` - Enable/disable quests
- `gain-experience(amount)` - Award bonus experience

## 🏗️ Architecture

The contract implements the standard NFT trait and includes:

- **Quest Management**: Dynamic quest creation and management
- **Player Progression**: Level and experience tracking system  
- **NFT Minting**: Automatic NFT creation upon quest completion
- **Marketplace**: Peer-to-peer trading functionality
- **Metadata Storage**: Rich NFT attributes including rarity and power

## 🎨 NFT Attributes

Each quest NFT includes:
- 🏷️ **Name**: Unique identifier
- 📝 **Description**: Quest lore and details
- 🖼️ **Image**: Visual representation
- ⭐ **Rarity**: Common, Rare, Epic, Legendary
- ⚡ **Power**: Numerical strength rating
- 🎯 **Quest ID**: Source quest reference

## 🛡️ Security Features

- Owner-only quest creation and management
- Transfer restrictions to prevent unauthorized moves
- Marketplace expiry system to prevent stale listings
- Quest completion tracking to prevent double rewards
- Level requirements for quest access

## 🤝 Contributing

We welcome contributions! Feel free to:
- Report bugs and issues
- Suggest new features
- Submit pull requests
- Improve documentation

## 📄 License

This project is open source and available under the MIT License.

---

*Start your quest today and build the ultimate NFT collection! 🚀*

