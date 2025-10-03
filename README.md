# BitOracle Market Protocol

**A Bitcoin-secured decentralized prediction market infrastructure, built on the Stacks L2.**

---

## 🧭 Overview

**BitOracle Market** is a decentralized prediction market protocol deployed on **Stacks**, leveraging Bitcoin's security guarantees through Proof of Transfer (PoX). It enables trustless event forecasting, oracle-based resolution, and Bitcoin-native settlement mechanisms.

This protocol provides a feature-rich and modular prediction market architecture where users can create, participate, and resolve outcome-based markets with transparency and finality rooted in Bitcoin.

---

## 📐 System Architecture

### 🔗 Components

* **Market Engine**: Manages market lifecycle, from creation to resolution.
* **Oracle Network**: Community-driven, reputation-based oracle system for resolving markets.
* **Liquidity Layer**: Outcome-based AMM-like liquidity pools with capped exposure and dynamic pricing.
* **Dispute Mechanism**: Allows trustless arbitration via token staking and peer voting.
* **Referral & Incentives**: Tracks referrers and shares protocol fees to incentivize growth.
* **Notification Engine**: Optional push system for real-time user alerts.

### ⛓️ Layer 2 Integration

The protocol runs on **Stacks**, a Bitcoin Layer 2, inheriting Bitcoin's finality and immutability. All market outcomes are eventually **Bitcoin-settled**, ensuring robustness and neutrality.

---

## 🔩 Contract Architecture

| Contract Component   | Description                                                  |
| -------------------- | ------------------------------------------------------------ |
| `markets`            | Primary registry of all prediction markets                   |
| `liquidity-pools`    | Maps outcome tokens to liquidity in STX                      |
| `positions`          | Tracks user-held positions per market outcome                |
| `oracles`            | Oracle registry including stake, reputation, and performance |
| `oracle-votes`       | Records individual oracle votes with confidence metrics      |
| `disputes`           | Logs disputes, proposed resolutions, and voting              |
| `referrals`          | Records referrer relationships and earning allocations       |
| `market-templates`   | Supports standardized market instantiation                   |
| `market-categories`  | Organizes markets for UI/UX discoverability                  |
| `market-analytics`   | Tracks volume, participation, and price movement             |
| `user-notifications` | Stores per-user market-related alerts                        |
| `featured-markets`   | Marks specific markets as promoted or curated                |
| `popular-markets`    | Tracks top 5 trending markets                                |

---

## 🔁 Data Flow

### 1. **Market Creation**

* Users deploy new markets manually or via templates.
* Parameters: outcomes, oracle, fees, duration, metadata.
* Category and tags are set for indexing.

### 2. **Liquidity Provision**

* LPs add STX to specific outcomes.
* Liquidity is capped per market to prevent manipulation.
* Liquidity updates drive price shifts (probabilistic odds).

### 3. **Position Purchase**

* Traders buy shares of outcomes based on pool prices.
* Price = (outcome liquidity / total liquidity) × multiplier.

### 4. **Market Resolution**

* Assigned oracles vote on the final outcome post-deadline.
* 80% consensus is required for resolution (`oracle-consensus-threshold`).
* Market is finalized or enters dispute phase.

### 5. **Dispute Handling**

* Disputers stake STX and submit evidence.
* Network votes to finalize or override outcome.

### 6. **Settlement**

* Winners claim STX rewards proportional to their outcome stake.
* Oracle and protocol fees are deducted before distribution.

---

## ⚖️ Core Parameters

| Parameter                   | Value             | Description                                 |
| --------------------------- | ----------------- | ------------------------------------------- |
| Protocol Fee                | `0.5%`            | Cut from each resolved market               |
| Admin Fee                   | `0.1%`            | Reserved for protocol operations            |
| Min Oracle Stake            | `1 STX`           | Required to register or vote                |
| Oracle Resolution Threshold | `80%`             | Minimum agreement among assigned oracles    |
| Market Duration Range       | `5 days – 1 year` | Based on Bitcoin block time estimate        |
| Dispute Period              | `~1 day`          | Number of blocks before resolution finality |
| Max Liquidity per Market    | `1,000,000 STX`   | Risk cap for each prediction pool           |

---

## 🧠 Features

* ✅ **Multi-Oracle Resolution**: Fault-tolerant voting mechanism with confidence metrics.
* 🚀 **Dynamic AMM Pricing**: Share prices auto-adjust as traders enter or exit.
* 🔁 **Dispute Resolution Layer**: Stake-based arbitration ensures fairness.
* 🛠️ **Market Templates**: Rapid deployment of common event structures.
* 📲 **Notification System**: Users can opt in for event-driven updates.
* 🤝 **Referral Rewards**: Referrers earn a portion of fees for invited users.
* 📊 **Comprehensive Analytics**: Track volume, user activity, price movement, and outcomes.
* 🔒 **Bitcoin-Settled Finality**: Every outcome is finalized via Bitcoin consensus (through Stacks).

---

## 🧾 Accessing the Contract

This smart contract is written in [Clarity](https://docs.stacks.co/write-smart-contracts/clarity-overview) and is deployable on any Stacks-compatible network (e.g., mainnet, testnet).

### Example Calls

```clarity
(get-market u1)
(get-market-odds u42 "Yes")
(get-referrer tx-sender)
(create-market-template "Title" "Desc" 0x01 (list "Yes" "No") u144 u5 u5 "sports" (list "football") none)
```

---

## 🔐 Security & Admin Controls

Only the protocol owner (set at deployment) can:

* Pause/unpause the protocol
* Update max liquidity
* Update fee recipient
* Promote featured markets

Use of `as-contract` ensures safe fund transfers during withdrawals and dispute resolutions.

---

## 🧪 Testing

The contract is modularized for robust unit testing via:

* `clarinet test` for all state-changing and read-only functions
* Edge-case testing for oracles, disputes, and conditional market triggers
* Gas profiling to maintain efficiency under high volume

---

## 🔍 Audits

> **Status**: *Pending / In progress / Complete*
>
> Once audited, the report will be published in this section.

---

## 📘 Resources

* [Stacks Documentation](https://docs.stacks.co/)
* [Clarity Language Reference](https://docs.stacks.co/write-smart-contracts/reference)
* [Stacks Blockchain Explorer](https://explorer.stacks.co)

---

## ⚖️ License

MIT License © 2025 BitOracle Market Protocol
