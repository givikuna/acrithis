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

## Slide 1
