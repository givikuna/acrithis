# Idea

This is the note for the idea itself.

The idea is to split up a proof into a set of dependencies in Lean into a Merkle Dependency Graph.

This splits up into three kinds of vertices, theorems, axioms, and definitions.

Definitions are like refinement/liquid types, sometimes full Martin-Löf types.
Theorems are Lean programs, and axioms are postulated terms (this is the right term, I believe).

## Harness

This can be made into an interesting kind of a harness.

The AI will make a proof, then split it into these three kinds of nodes.

Once it does that, the singular source of truth that will be built into this tool will verify the correctness of the lemmas and dependencies the AI is using if it has already seen them.

If it has not yet seen them, one can manually verify each node in the dependency graph created to double-check the work of the model.

One can also assign AI models to do this for them.

This makes the verification more atomic in design, which is great for proofs that have many moving parts.

If all the underlying theorems can be held, the idea itself could be correct.

## Issues & Solutions

### Contradictions

A lot of the modern AI-based proofs rely heavily on proof by contradiction.

This is important toa account for in this formalization.

### Mathematical Foundations

It is important to get this straight.

Not yet formalized whatsoever, at least by me at the time of writing this (check `blame`).
