# ClarityDev 

A comprehensive smart contract IDE for the Stacks ecosystem, built with modern web technologies and powered by Clarity smart contracts.

##  Features

- **Visual Smart Contract Editor** - Syntax highlighting, auto-completion, and real-time error checking
- **Integrated Testing Suite** - Built-in unit testing with Clarinet integration
- **One-Click Deployment** - Deploy to mainnet, testnet, or local environments
- **Project Collaboration** - Share projects with team members and manage permissions
- **Contract Templates** - Pre-built templates for common use cases (DeFi, NFTs, DAOs)
- **Gas Estimation** - Real-time gas usage prediction and optimization suggestions
- **Contract Verification** - Automated contract verification on deployment
- **Version Control** - Built-in Git integration for contract versioning

##  Architecture

### Smart Contract Layer
- **ClarityDev Contract** - Manages project creation, collaboration, and deployment tracking
- **On-chain project metadata** - Store project information on the blockchain
- **Deployment history** - Track all contract deployments with gas usage metrics

### Frontend Stack
- **React 18** with TypeScript
- **Monaco Editor** for code editing
- **Stacks.js** for blockchain interactions
- **Tailwind CSS** for styling
- **Vite** for fast development

### Backend Services
- **Clarinet** integration for testing and deployment
- **Stacks API** for blockchain data
- **IPFS** for storing large project files

##  Quick Start

### Prerequisites
- Node.js 18+
- Clarinet CLI
- Stacks wallet (Hiro Wallet recommended)

### Installation

```bash
# Clone the repository
git clone https://github.com/ese091/ClarityDev.git
cd claritydev

# Install dependencies
npm install

# Install Clarinet (if not already installed)
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.8.0/clarinet-linux-x64.tar.gz | tar xz
sudo mv clarinet /usr/local/bin/

# Start the development server
npm run dev
```

### Deploy the Smart Contract

```bash
# Initialize Clarinet project
clarinet new claritydev-contracts
cd claritydev-contracts

# Add the contract
cp ../contracts/claritydev.clar contracts/

# Test the contract
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

##  Project Structure

```
claritydev/
├── src/
│   ├── components/          # React components
│   ├── pages/              # Page components
│   ├── hooks/              # Custom React hooks
│   ├── utils/              # Utility functions
│   └── types/              # TypeScript type definitions
├── contracts/              # Clarity smart contracts
│   └── claritydev.clar
├── tests/                  # Contract tests
│   └── claritydev_test.ts
├── public/                 # Static assets
└── docs/                   # Documentation
```

##  Smart Contract Functions

### Project Management
- `create-project` - Create a new smart contract project
- `add-collaborator` - Add team members to projects
- `update-project-hash` - Update contract code hash
- `get-project` - Retrieve project information
- `get-user-projects` - Get all projects for a user

### Deployment Tracking
- `record-deployment` - Record successful deployments
- `pay-platform-fee` - Pay platform usage fees

### Read-Only Functions
- `is-project-owner` - Check project ownership
- `is-collaborator` - Check collaboration permissions
- `get-project-count` - Total projects on platform


##  Deployment Guide

### Local Development
```bash
npm run dev 