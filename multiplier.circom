pragma circom 2.0.0;

/*
    This circuit proves that we know two private inputs (a, b)
    that multiply together to equal a public output (c).
*/

template Multiplier() {
    // 1. Declaration of Signals
    signal input a;  // Private Input
    signal input b;  // Private Input
    signal output c; // Public Output

    // 2. Constraints (The Logic)
    // "<==" means "Assign Value AND Enforce Constraint"
    c <== a * b;
 }

// 3. Main Component
// 'public [c]' means 'c' is the ONLY number revealed to the Verifier (Smart Contract).
// 'a' and 'b' remain hidden.
component main = Multiplier();