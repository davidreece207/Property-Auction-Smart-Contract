# 🏡 Property Auction Smart Contract

A decentralized property auction system built on the Stacks blockchain using Clarity smart contracts.

## 🌟 Features

- 🏠 **Property Registration**: Register properties with title, description, and starting price
- 🎯 **Auction Management**: Start time-limited auctions with reserve prices
- 💰 **Bidding System**: Place bids with automatic highest bidder tracking
- 🔐 **Fund Management**: Secure deposit and withdrawal system
- ⏰ **Time-based Auctions**: Block height-based auction endings
- 🏆 **Winner Selection**: Automatic property transfer to highest bidder

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet with STX tokens

### Installation

```bash
git clone https://github.com/davidreece207/Property-Auction-Smart-Contract
cd Property-Auction-Smart-Contract
clarinet check
```

### Running Tests

```bash
npm install
npm test
```

## 📋 Contract Functions

### Property Management

#### `register-property`
Register a new property for auction.
```clarity
(register-property "Modern Villa" "Beautiful 3BR villa with pool" u1000000)
```

#### `get-property`
Retrieve property details by ID.
```clarity
(get-property u1)
```

### Auction Management

#### `start-auction`
Start an auction for a registered property.
```clarity
(start-auction u1 u144 u1000000) ;; property-id, duration-blocks, reserve-price
```

#### `end-auction`
End an active auction (callable after end-block).
```clarity
(end-auction u1)
```

#### `cancel-auction`
Cancel an auction with no bids (owner only).
```clarity
(cancel-auction u1)
```

### Bidding

#### `place-bid`
Place a bid on an active auction.
```clarity
(place-bid u1 u1500000) ;; property-id, bid-amount
```

#### `withdraw-bid`
Withdraw your bid after auction ends (non-winners only).
```clarity
(withdraw-bid u1)
```

### Fund Management

#### `deposit-funds`
Deposit STX tokens to your auction balance.
```clarity
(deposit-funds u1000000)
```

#### `withdraw-funds`
Withdraw STX tokens from your auction balance.
```clarity
(withdraw-funds u500000)
```

## 📊 Read-Only Functions

- `get-auction` - Get auction details
- `get-bid` - Get specific bid information
- `get-user-balance` - Check user's auction balance
- `get-total-properties` - Total registered properties
- `get-total-active-auctions` - Active auctions count
- `is-auction-ended` - Check if auction has ended
- `get-current-block-height` - Current block height

## 🎯 Usage Example

1. **Register Property** 🏠
   ```clarity
   (register-property "Luxury Apartment" "Downtown 2BR apartment" u800000)
   ```

2. **Deposit Funds** 💰
   ```clarity
   (deposit-funds u1000000)
   ```

3. **Start Auction** 🎯
   ```clarity
   (start-auction u1 u144 u800000) ;; 144 blocks ≈ 24 hours
   ```

4. **Place Bids** 💸
   ```clarity
   (place-bid u1 u900000)
   ```

5. **End Auction** 🏆
   ```clarity
   (end-auction u1)
   ```

## 🔒 Security Features

- Owner-only property registration and auction management
- Automatic fund escrow during bidding
- Reserve price protection
- Time-based auction expiry
- Secure fund transfers

## 🛠️ Error Codes

- `u100` - Owner only operation
- `u101` - Property not found
- `u102` - Auction not active
- `u103` - Bid too low
- `u104` - Auction ended
- `u105` - Not highest bidder
- `u106` - Transfer failed
- `u107` - Property already exists
- `u108` - Auction still active
- `u109` - No bids placed
- `u110` - Insufficient funds

## 📈 Contract Stats

- **Lines of Code**: 200+ lines
- **Functions**: 12 public, 8 read-only
- **Data Maps**: 4 storage maps
- **Constants**: 11 error codes

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📄 License

This project is open source and available under the MIT License.

---

Built with ❤️ on Stacks blockchain using Clarity smart contracts.
