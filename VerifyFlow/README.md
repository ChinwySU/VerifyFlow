# VerifyFlow

A decentralized product verification and tracking smart contract built on Stacks, secured by Bitcoin.

## Overview

VerifyFlow provides an immutable, transparent system for tracking product authenticity throughout the manufacturing and distribution lifecycle. By leveraging blockchain technology, it creates a trustless verification network where manufacturers, distributors, and consumers can validate product authenticity and provenance.

## Features

- **Product Registration**: Register new products with manufacturing details and facility information
- **Stage Tracking**: Monitor products through manufacturing, quality control, dispatch, and authentication stages
- **Ownership Transfer**: Securely transfer product ownership between verified entities
- **Verification Logs**: Comprehensive, immutable audit trail of all product movements and verifications
- **Entity Verification**: Manufacturers can authorize trusted entities to interact with their products
- **Anti-Counterfeiting**: Blockchain-based proof of authenticity

## Product Stages

| Stage | Code | Description |
|-------|------|-------------|
| Manufactured | `u0` | Product created and registered at origin facility |
| Quality Check | `u1` | Product undergoing quality assurance verification |
| Dispatched | `u2` | Product transferred to distribution network |
| Authenticated | `u3` | Product authenticity verified by authorized entity |

## Core Functions

### Public Functions

#### `register-product`
Registers a new product on the blockchain and returns its unique ID.
```clarity
(register-product 
    (product-name (string-ascii 100))
    (origin-facility (string-ascii 100))
    (target-facility (string-ascii 100)))
```

#### `update-product-stage`
Updates the verification stage of an existing product.
```clarity
(update-product-stage 
    (product-id uint)
    (new-stage uint)
    (facility (string-ascii 100))
    (remarks (string-ascii 256)))
```

#### `transfer-ownership`
Transfers product ownership to a new entity in the supply chain.
```clarity
(transfer-ownership 
    (product-id uint)
    (new-owner principal)
    (facility (string-ascii 100))
    (remarks (string-ascii 256)))
```

#### `verify-entity`
Authorizes an entity to manage and verify your products.
```clarity
(verify-entity (entity principal))
```

#### `revoke-entity`
Revokes an entity's verification privileges.
```clarity
(revoke-entity (entity principal))
```

### Read-Only Functions

- `get-product`: Retrieve complete product information by ID
- `get-verification`: Access specific verification log entry
- `get-log-count`: Get total number of verification logs for a product
- `is-entity-verified`: Check if an entity is authorized by a manufacturer

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| `u100` | `err-admin-only` | Operation restricted to contract administrator |
| `u101` | `err-product-not-found` | Product ID does not exist |
| `u102` | `err-access-denied` | Caller lacks necessary permissions |
| `u103` | `err-product-exists` | Product already registered |
| `u104` | `err-invalid-stage` | Invalid stage code provided |

## Use Cases

- **Luxury Goods**: Combat counterfeiting of high-value items (watches, handbags, jewelry)
- **Electronics**: Verify authenticity of smartphones, laptops, and components
- **Pharmaceuticals**: Ensure medication authenticity and prevent fake drugs
- **Fashion**: Authenticate designer clothing and accessories
- **Art & Collectibles**: Provide digital certificates of authenticity
- **Automotive Parts**: Verify genuine OEM components
- **Consumer Electronics**: Track warranty and ownership history

## Security Features

- Only current owners or verified entities can update products
- All verification logs are permanently recorded and immutable
- Complete chain of custody tracked on-chain
- Manufacturer-controlled entity verification system
- Bitcoin-level security through Stacks blockchain

## Anti-Counterfeiting Workflow

1. **Manufacturer** registers authentic product at production
2. **Quality Control** updates stage after inspection
3. **Distributor** receives ownership transfer with verification
4. **Retailer** confirms receipt and authenticates product
5. **Consumer** can verify entire product history on-chain

## Getting Started

### For Manufacturers
1. Deploy the contract or use existing deployment
2. Register products using `register-product`
3. Authorize trusted distributors with `verify-entity`
4. Track products through the supply chain

### For Distributors
1. Receive product ownership via `transfer-ownership`
2. Update product stages as needed
3. Transfer to next entity in the chain

### For Consumers
1. Look up product ID (typically via QR code or NFC tag)
2. Use `get-product` to view current status
3. Use `get-verification` to view complete history
4. Verify authenticity by checking manufacturer address

## Integration Example

Products can be tagged with:
- **QR Codes**: Scan to view blockchain verification
- **NFC Tags**: Tap-to-verify for instant authentication
- **Holographic Labels**: Physical security combined with blockchain proof
- **Serial Numbers**: Cross-reference with blockchain registry

## Benefits

✅ **Immutable Records**: Cannot be altered or deleted  
✅ **Transparency**: Complete visibility into product journey  
✅ **Trust**: No central authority required  
✅ **Security**: Protected by Bitcoin's proof-of-work  
✅ **Scalability**: Handle millions of products  
✅ **Cost-Effective**: Lower costs than traditional verification systems  
