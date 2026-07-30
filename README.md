# Secure Doctor-Patient Messaging

## Overview
Secure Doctor-Patient Messaging is a blockchain-based decentralized application built on the Aptos network using the Move programming language. This project provides an educational prototype demonstrating how healthcare professionals and patients could securely communicate while maintaining data integrity, privacy, and immutable message records on the blockchain.

## Problem Statement
In traditional healthcare systems, maintaining a verifiable, tamper-evident communication record between doctors and patients can be challenging. Patients and doctors need a way to communicate where the timestamp, sender, and recipient of every message are immutably recorded, preventing either party from denying a communication occurred.

## Solution
This project leverages the Aptos blockchain and Move smart contracts to solve this problem. It establishes a trustless messaging platform where users can register as doctors or patients. Every message sent is assigned a unique ID, timestamped, and stored on-chain in the message boxes of both the sender and the recipient, ensuring a complete and transparent audit trail.

> [!WARNING]
> ## Important Privacy Note
> This project is an **educational prototype** and is **not** a production healthcare system.
> **Never store real patient medical information in plaintext on a public blockchain.**
> Any sensitive healthcare data (represented as `ciphertext` in this contract) must be heavily encrypted in the application layer *before* being submitted to the blockchain. A public blockchain is inherently transparent, meaning anyone can view the stored data. This project does not claim to be HIPAA or GDPR compliant.

## Features
- **Doctor and Patient Registration**: Users can register and initialize their decentralized message boxes.
- **Role Handling**: The system tracks whether an account belongs to a doctor or a patient.
- **Secure Message Submission**: Users can send messages to registered recipients.
- **Message IDs**: A global counter assigns a unique ID to every message.
- **Timestamps**: Every message is securely timestamped upon creation.
- **Read/Unread Status**: Recipients can mark messages as read to acknowledge receipt.
- **Access Control**: Strict assertions ensure only authorized recipients can read/modify their messages.
- **Events**: The contract emits `MessageSentEvent` and `MessageReadEvent` for easy off-chain tracking.

## Technology Stack
- **Aptos Blockchain**
- **Move Programming Language**
- **Aptos Framework**
- **Aptos CLI** (for testing and deployment)

## Project Structure
```text
SecureDoctorPatientMessaging/
├── sources/
│   └── project.move       # The main Move smart contract
├── tests/
│   └── project_tests.move # Unit tests for the smart contract
├── Move.toml              # Project configuration and dependencies
├── README.md              # Project documentation
└── .gitignore             # Git ignore file
```

## Smart Contract Functions

### `initialize_message_box(user: &signer, is_doctor: bool)`
Initializes a message box for a new user. It sets up an empty message list and assigns the user's role (doctor or patient).

### `send_message(sender: &signer, recipient_addr: address, ciphertext: String)`
Sends a message to a recipient. It verifies both users are registered, rejects empty messages, assigns a unique message ID, stores the timestamp, sets the message as unread, and saves it to both users' message boxes. Emits a `MessageSentEvent`.

### `mark_message_as_read(user: &signer, message_id: u64)`
Allows a recipient to mark a received message as read. It verifies the caller is the intended recipient, updates the `is_read` status, and emits a `MessageReadEvent`.

### `get_message_count(user_addr: address): u64`
A view function that returns the total number of messages in a user's message box.

### `is_registered(user_addr: address): bool`
A view function to check if a specific address has registered a message box.

### `is_doctor(user_addr: address): bool`
A view function to check if a registered address holds a doctor role.

## Events
- **`MessageSentEvent`**: Emitted when a new message is successfully sent. Contains the `message_id`, `sender`, `recipient`, and `timestamp`.
- **`MessageReadEvent`**: Emitted when a recipient marks a message as read. Contains the `message_id`, `recipient`, and `timestamp`.

## How It Works

```mermaid
flowchart TD
    A[Doctor / Patient] -->|1. Write Message| B[Client Application]
    B -->|2. Encrypts Message| C[Smart Contract `send_message`]
    C -->|3. Validates & Timestamps| D[(Aptos Blockchain)]
    D -->|4. Stores: ID + Sender + Recipient + Ciphertext| E[Sender & Recipient MessageBoxes]
    C -->|5. Emits| F[MessageSentEvent]
```

## Installation
1. Install the [Aptos CLI](https://aptos.dev/tools/aptos-cli/install-cli).
2. Clone this repository to your local machine.

## Run and Test
To compile the smart contract and run the unit tests, use the following commands:
```bash
aptos move compile
aptos move test
```

## Security Considerations
- **Application-Layer Encryption**: The `ciphertext` field implies that data is encrypted off-chain. The smart contract itself does not perform encryption.
- **Public Visibility**: All data on a public blockchain is visible to anyone. Do not store plaintext PII (Personally Identifiable Information) or PHI (Protected Health Information).
- **Prototype Status**: This is an educational tool meant to demonstrate Aptos and Move capabilities.

## Future Improvements
- **Frontend UI**: Develop a web interface for users to easily interact with the contract.
- **Wallet Connection**: Integrate Aptos wallets (e.g., Petra, Martian) for signing transactions.
- **Client-Side Encryption**: Implement robust end-to-end encryption in the frontend application before submitting the `ciphertext` to the blockchain.
- **Improved Access Control**: Introduce more granular permissions (e.g., revoking access or timed access).
- **Message Search**: Index messages off-chain for efficient searching and filtering.

## Author
Nikita Biradar
