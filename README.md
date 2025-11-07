# Nix Bitcoin/Lightning Regtest Lab

This repository contains a complete, self-starting development environment for Bitcoin and Lightning Network (Core Lightning) experimentation. It is designed to be opened with [Google Firebase Studio](https://idx.dev/) and uses a Nix-based configuration (`.idx/dev.nix`) to provide a fully reproducible lab.

When you start this workspace, it automatically launches a `bitcoind` node and a `lightningd` (Core Lightning) node in **regtest mode**, with a pre-mined chain of 101 blocks.

---
## 🚀 Automated Lab Setup

This environment is fully automated. When you (re)start the workspace, the `onStart` hook in `.idx/dev.nix` performs the following steps:

1.  Creates temporary data directories in `/tmp/` for Bitcoin and Core Lightning.
2.  Starts `bitcoind` in `regtest` mode.
3.  Waits for the `bitcoind` RPC server to be fully responsive.
4.  Creates a new Bitcoin RPC wallet named `regtest_wallet`.
5.  **Mines 101 blocks** to this wallet. This makes the chain active and provides a spendable balance for opening Lightning channels.
6.  Starts `lightningd` (Core Lightning) in `regtest` mode, configured to use the `bitcoind` node.

---

## ✅ Verifying the Lab

After the environment starts (it may take 10-20 seconds), you can verify that all services are running correctly by opening the built-in terminal. The `onStart` script sets up environment variables (`$BITCOIN_DATA_DIR` and `$CLN_DATA_DIR`) for you.

### 1. Check Bitcoin

Run the following command to check the status of `bitcoind`:

```bash
bitcoin-cli -regtest -datadir=$BITCOIN_DATA_DIR getblockchaininfo
```

You should see a JSON response confirming "chain": "regtest" and "blocks": 101.

### 2 . Check Lightning 
Run the following command to check the status of Lightning

```bash
lightning-cli --network=regtest --lightning-dir=$CLN_DATA_DIR getinfo
```
You should see a JSON response with your node's details, confirming "network": "regtest" and "blockheight": 101.

## 📦 Core Components
This environment is built using the following packages from the Nix stable-24.05 channel:

pkgs.bitcoin: Bitcoin Core

pkgs.clightning: Core Lightning

pkgs.python311: Python 3.11

pkgs.python3H11Packages.websockets: A dependency for a Core Lightning plugin

## 🎯 Project Goal

This lab provides the perfect foundation for developing and testing Lightning applications. The next logical step is to install LNbits and configure it to use our new Core Lightning regtest node as its funding source.