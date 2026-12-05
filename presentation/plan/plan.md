# Plan for presentation

## In Order:

Name & project name.
(Decomposing Proofs into Dependency Graphs and its Use Case)
(By Givi Tsvariani)

Hallucination Problem
(LLMs make correct-looking math proofs)
(LLM generated Lean is too long and hard to read through)
(Show an example of an LLM citing a proof that doesn't exist (do an experiment to do this))
(Show a lean code that compiles that isn't actually correct)

How Lean4 is actually good

Curry-Howard Correspondence & How it relates to Lean

Explain Dependency Graphs

Explain how a proof can be split up into a dependency graph (without Lean, just each part of a proof).

Explain how to split it into smaller theorems and lemmas, and build on that.

Give an example of a couple different proofs:

- 1: Simple proof (TBD)
- 2: Proof by Contradiction (sqrt2 is irrational)
- 3: Another simple proof by contradiction (TBD exactly which one)
- 4: Pigeonhole principle proof (TBD)

State that this can be done automatically by an LLM with a database and a harness to work on said database.

How you can store axioms/theorems as lean programs
Explain how definitions can be stored like that too (obv as types but still)

Explain a node in this database can be
Explain what it can do

Then give one of the examples of one of the proofs given before as if it was a database node like this.

Explain that you can hash a program based on its dependencies
Give an example

Explain what a database that works like a content-addressed store is

Explain a Merkle DAG

The Merkle Property

- A node's hash includes its dependencies' hashes
- Consequences
    - Tamper-evidence - change any ancestor, root changes
    - Deduplication - identical subproofs collapse
    - Content addressed lookup - `store/<aa>/<hash>/`
    - Partial verification - verify a node with only its local transitive deps

Acyclicity is structural and enforced through the structure itself

- To insert `A` depending on `B` a `B` must exist (a hash must be known)
- Application layer still rechecks
- Visual: the circular-hash paradox drawn as a loop with a red X

(This should be as quickly explained as possibly as to avoid taking too long on things)

(I'm not gonna explain the CLI or the code or anything like that, that's too subject to change)

The AI Harness:

- A model produces a proof
- Splits it into nodes (still in natural language)
- Then makes the natural language lemmas and axioms into Lean4 versions (if one that is identical already exists in the database it can simply pull that one instead of a new one)
- And the ones it doesn't find in the database it writes in Lean4
- So we have 2 kinds of nodes, known nodes, and new nodes
- The known nodes are already in store and verified
- The new nodes can be verified by a human (and its easy with a nice GUI)
- If every dependency holds, the composition holds

## Slide 1 - Title

- Title: Decomposing Proofs into Dependency Graphs and its Use Cases
- Name: Givi Tsvariani

## Slide 2 - The Hallucination Problem

- LLMs generate correct-looking math proofs
- LLM-generated Lean is too long and hard to read
- They confidently cite proofs that don't exists
- They produce code that don't exist
- They produce code that compiles but isn't semantically correct

## Slide 3 - Concrete Hallucination Example

- Screenshot of code block of the LLM citing a fake theorem / broken Lean snippet (need to get this somehow)

## Slide 4 - Lean4

- Dependent Type Theory
- Proofs are programs; the kernel is small and trusted (same as minimizing the number of axioms)
- Fully formal verification
- Active ecosystem (`Mathlib`)

## Slide 5 - Curry-Howard Correspondence

- Propositions are Types
- Proofs are Programs
- Simplification is Evaluation

Might make a table for this.

Explain what Curry-Howard Correspondence is here.

## Slide 6 - Dependency Graphs

- A graph where `A -> B` means `A depends on B`
- Roots = Axioms (no dependencies)
- DAG, not tree (shared subproofs)

(Should probably include an example of both a Tree and a DAG)

## Slide 7 - Splitting a Proof into a Graph

- Given a proof in natural language, we can split it into lemmas/axioms
- Each piece becomes a node on this graph
- Edges are uses between the lemmas

## Slide 8 - Example 1:

- One proof split into this
- Still using natural language
- Probably the simplest proof I can pick

## Slide 9 - Example 2: Root2 Irrationality

- Just show that here

## Slide 10 - Automation

- An LLM can produce a proof
- It can then split it into natural language nodes
- Then add to each node a Lean proof

## Slide 11 - Database Model

- Nodes are immutable units of the database (store)
- Three kinds:
    - Axiom - Postulated term (human-only)
    - Theorem - Lean program (proof)
    - Strategy - Induction, Pigeonhole, etc...
    - Definitions - (where do definitions fit)
- Each node has a name, type, Lean source, LaTeX doc (natural language), dependencies, and hash (hashes will be explained later, I should state this during the presentation)

## Slide 12 - Definitions as Types

- Definitions are Types
- Where do the definitions go into the database

## Slide 13 - Hashing a Node

- What a hash is
- How a node can he hashed
- What a hash means for hte node
- Same content -> Same Hash -> Same Location -> Deduplication
- Inspired by the Nix store

## Slide 14 - Merkle DAG

- A DAG where each node's hash includes its dependencies' hashes
- The root hash transitively commits to the entire proof tree
- Show a visual of this

## Slide 15 - The Merkle Property Consequences

- Tamper-evidence
- Deduplication
- Content-addressed lookup
- Partial verification

## Slide 16 - Acyclicity is Structural

- To insert `A` depending on `B`, `B`'s hash must exist
- `A`'s hash depends on `B`'s hash
- So `B` cannot later depend on `A` without changing `A`'s hash -> circular
- The circular-hash paradox might want to be shown here

## Slide 17 - The Harness

- Model produces a proof
- Splits it into nodes (natural language first)
- Formalizes each lemma/axiom into Lean4
- Looks up if an identical node exists in teh store
- Then we get two kinds of nodes: New Nodes and Known Nodes

## Slide 18 - The Human Verification

- The whole DAG for a proof can be shown in a GUI
- A human could verify the nodes one at a time (atomic)
- AI can verify other AI's nodes (as a first pass)
- Only humans can mark `HumanVerified` or add axioms

## Slide 19 - Citations

TO-DO
