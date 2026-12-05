## Decomposing Proofs into Dependency Graphs and its Use Cases

- By: Givi Tsvariani

---

## The Hallucination Problem

- LLMs generate correct-looking math proofs
- LLM-generated Lean is too long and hard to read
- They confidently cite proofs that don't exists
- They produce code that don't exist
- They produce code that compiles but isn't semantically correct

---

## Concrete Hallucination Example

- Screenshot of code block of the LLM citing a fake theorem / broken Lean snippet (need to get this somehow)

---

## Lean4

- Dependent Type Theory
- Proofs are programs; the kernel is small and trusted (same as minimizing the number of axioms)
- Fully formal verification
- Active ecosystem (`Mathlib`)

---

## Curry-Howard Correspondence

- Propositions are Types
- Proofs are Programs
- Simplification is Evaluation

Might make a table for this.

Explain what Curry-Howard Correspondence is here.

---

## Dependency Graphs

- A graph where `A -> B` means `A depends on B`
- Roots = Axioms (no dependencies)
- DAG, not tree (shared subproofs)

(Should probably include an example of both a Tree and a DAG)

---

## Splitting a Proof into a Graph

- Given a proof in natural language, we can split it into lemmas/axioms
- Each piece becomes a node on this graph
- Edges are uses between the lemmas

---

## Example 1:

- One proof split into this
- Still using natural language
- Probably the simplest proof I can pick

---

## Example 2: Root2 Irrationality

- Just show that here

---

## Automation

- An LLM can produce a proof
- It can then split it into natural language nodes
- Then add to each node a Lean proof

---

## Database Model

- Nodes are immutable units of the database (store)
- Three kinds:
    - Axiom - Postulated term (human-only)
    - Theorem - Lean program (proof)
    - Strategy - Induction, Pigeonhole, etc...
    - Definitions - (where do definitions fit)
- Each node has a name, type, Lean source, LaTeX doc (natural language), dependencies, and hash (hashes will be explained later, I should state this during the presentation)

---

## Definitions as Types

- Definitions are Types
- Where do the definitions go into the database

---

## Hashing a Node

- What a hash is
- How a node can he hashed
- What a hash means for hte node
- Same content -> Same Hash -> Same Location -> Deduplication
- Inspired by the Nix store

---

## Merkle DAG

- A DAG where each node's hash includes its dependencies' hashes
- The root hash transitively commits to the entire proof tree
- Show a visual of this

---

## The Merkle Property Consequences

- Tamper-evidence
- Deduplication
- Content-addressed lookup
- Partial verification

---

## Acyclicity is Structural

- To insert `A` depending on `B`, `B`'s hash must exist
- `A`'s hash depends on `B`'s hash
- So `B` cannot later depend on `A` without changing `A`'s hash -> circular
- The circular-hash paradox might want to be shown here

---

## The Harness

- Model produces a proof
- Splits it into nodes (natural language first)
- Formalizes each lemma/axiom into Lean4
- Looks up if an identical node exists in teh store
- Then we get two kinds of nodes: New Nodes and Known Nodes

---

## The Human Verification

- The whole DAG for a proof can be shown in a GUI
- A human could verify the nodes one at a time (atomic)
- AI can verify other AI's nodes (as a first pass)
- Only humans can mark `HumanVerified` or add axioms

---

## Citations

TO-DO
