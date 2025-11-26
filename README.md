# Day 7: Zero-Knowledge Proofs with Circom & SnarkJS 

We proved knowledge of secret factors (3 × 11 = 33) on Base Sepolia blockchain without revealing them. The transaction data contains **no trace** of the private inputs.

---

##  What This Project Does

This is a complete zero-knowledge proof circuit that demonstrates **On-Chain Privacy**. It uses **Groth16 zk-SNARKs** to prove you know two numbers that multiply to 33, without revealing those numbers.

**The Circuit:** `multiplier.circom`
- **Private Inputs:** `a`, `b` (secret factors)
- **Public Output:** `c` (the product)
- **Constraint:** `c = a * b`

**Key Insight:** Circuits use mathematical constraints, not traditional programming logic. No `if/else`—just pure math that either satisfies or fails.

---

## 🚀 Quick Setup

### Prerequisites
```bash
# Install Rust (for Circom)
curl --proto '=https' --tlsv1.2 https://sh.rustup.rs -sSf | sh

# Install Circom
git clone https://github.com/iden3/circom.git
cd circom && cargo install --path circom

# Install SnarkJS
npm install -g snarkjs
```

### Build the Circuit (4 Steps)

**1. Compile Circuit**
```bash
circom multiplier.circom --r1cs --wasm --sym
```

**2. Trusted Setup (Powers of Tau)**
```bash
snarkjs powersoftau new bn128 12 pot12_0000.ptau -v
snarkjs powersoftau contribute pot12_0000.ptau pot12_0001.ptau --name="First" -v
snarkjs powersoftau prepare phase2 pot12_0001.ptau pot12_final.ptau -v
```

**3. Generate Keys**
```bash
snarkjs groth16 setup multiplier.r1cs pot12_final.ptau circuit_0000.zkey
snarkjs zkey contribute circuit_0000.zkey circuit_final.zkey --name="1st" -v
snarkjs zkey export verificationkey circuit_final.zkey verification_key.json
```

**4. Generate Solidity Verifier**
```bash
snarkjs zkey export solidityverifier circuit_final.zkey contracts/Verifier.sol
```

---

## 🔐 Generate a Proof

**Step 1:** Create `input.json` with your secret values:
```json
{ "a": 3, "b": 11 }
```

**Step 2:** Generate witness and proof:
```bash
# Calculate witness
node multiplier_js/generate_witness.js multiplier_js/multiplier.wasm input.json witness.wtns

# Create proof
snarkjs groth16 prove circuit_final.zkey witness.wtns proof.json public.json

# Verify locally
snarkjs groth16 verify verification_key.json public.json proof.json
```

**Step 3:** Deploy `contracts/Verifier.sol` and call `verifyProof()` with the generated proof parameters.

---

## 📚 What We Learned

1. **Circuits ≠ Code:** You write constraints (`<==`), not logic. Math must balance or proof fails.
2. **Private vs Public:** Private inputs (`a`, `b`) generate the proof but never leave your machine. Only public output (`c`) goes on-chain.
3. **Trusted Setup:** The ceremony generates cryptographic parameters. Production systems use multi-party computation.
4. **The Verifier:** Auto-generated Solidity that verifies proofs using elliptic curve pairings (Groth16).

---

## 🎓 The Pipeline

```
Circuit (.circom)
  ↓ compile
R1CS (constraints)
  ↓ trusted setup
Proving/Verification Keys (.zkey)
  ↓ witness generation
Proof (.json)
  ↓ deploy & verify
Smart Contract (Verifier.sol) → ✅ true
```

---

## 📦 Project Structure

```
day7-zk-circuit/
├── multiplier.circom          # Circuit source (constraint system)
├── contracts/Verifier.sol     # Generated Solidity verifier
├── input.json                 # Private inputs (a=3, b=11)
├── proof.json                 # Generated zero-knowledge proof
├── public.json                # Public output (c=33)
└── verification_key.json      # Verification parameters
```

---

## 🔗 Proof of Work

**Verifier Contract:** `0x6A09ECC17b5A62a15e0c2630Bc784BfE5763dD9F` (Base Sepolia)  
**Status:** ✅ `verifyProof` returns `true`

---

## 🛠️ Resources

- [Circom Documentation](https://docs.circom.io/)
- [SnarkJS GitHub](https://github.com/iden3/snarkjs)
- [Groth16 Paper](https://eprint.iacr.org/2016/260.pdf)
- [ZK Proofs Primer](https://blog.cryptographyengineering.com/2014/11/27/zero-knowledge-proofs-illustrated-primer/)