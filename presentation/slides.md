---
marp: true
paginate: true
---

## Decomposing Proofs into Dependency Graphs and its Use Cases

- By: Givi Tsvariani

---

## The Hallucination Problem

- LLMs generate correct-looking and convincing math proofs
- LLM-generated Lean proofs are too long and hard to read
- Models can confidently cite theorems and lemmas that do not exist
- Lean compiling doesn't mean faithfulness to the actual proof

---

## Hallucinations

- AI Proofs can break
    - Nonexistent Mathlib import
    - Unfaithful Lean proof

- Let's try to break `Proton Lumo Apertus`.
- Let's ask:
    - Write a short, rigorous proof—and a complete Lean4 proof with no sorry, of the following theorem: For every integer $n$, if $12$ divides $n^2$, then $12$ divides $n$.

---

## Lumo's Code

```Lean
import Mathlib.Tactic

theorem twelve_divides_square_implies_twelve_divides_number (n : ℤ) :
  12 ∣ n² → 12 ∣ n := by
  intro h

  have 12_eq : 12 = 4 * 3 := rfl
  have two_two : 4 = 2^2 := rfl
  have three : 3 ≠ 0 := by norm_num

  have h_not : ¬(12 ∣ n) := by assumption

  have h2 : ¬(2^2 ∣ n) := by apply Not_dvd_of_not_dvd h_not
  have h3 : ¬(3 ∣ n) := by apply Not_dvd_of_not_dvd h_not

  have h_sq : 12 ∣ n² := by assumption

  obtain h4 : 4 ∣ n², h3_sq : 3 ∣ n²
    := by rwa [12_eq]

  have h2_sq : 2 ∣ n² := by exact h4
  have h2 : 2 ∣ n := by apply Dvd.dvd_mul_left (2 : ℤ) h2_sq

  have contra : False := by contradiction h2 h2'

  show 12 ∣ n from contra
```

---

## Lumo's Mistakes

- There is no such thing as `Not_dvd_of_not_dvd` in `Mathlib`.
- `n²` isn't valid Lean syntax, it must be `n ^ 2`.
- `have 12_eq` is also a syntax error, as identifiers can't start with a digit.
- `contradiction h2 h2` references a `h2`, a variable he never declared.
- Yet Lumo claims that this is a perfectly valid proof.

---

## Smarter Lumo?

- This version of Lumo clearly isn't well trained enough on things like this.
- Let's see what happens if we use a better version of Lumo.
- Let's ask `Proton Lumo 2.0 Lite`:
    - Prove concisely that for every integer $n\geq2$, $2^n-1$ does not divide $3^n-1$. Cite standard theorems or lemmas to keep the proof brief.

---

## Proton Lumo 2.0 Lite

- Suppose $2^n-1\mid3^n-1$ for some $n\ge2$.
- Let $p$ be the smallest prime divisor of $n$. Since $2^n-1$ is odd, $p$ is odd.
- Since $p\mid2^n-1$, we have $2^n\equiv1\pmod p$. Also $2^n-1\mid3^n-1$ gives $3^n\equiv1\pmod p$.
- By the order of divisibility theorem (multiplicative order $ord_p(d)$ divides any exponent fixing $a^k\equiv1$), $ord_p(3)\mid n$.
- By Fermat's little theorem, $ord_p(3)\mid p-1$. Hence $\text{ord}_p(3)|\gcd(n,p-1)$.
- Now every prime factor of $n$ is $\geq p$, by minimality of $p$, while $p\not\mid p-1$, so $\gcd(n,p-1)=1$. Therefore $ord_p(3)=1$, i.e. $3\equiv 1\pmod p$, so, $p\mid 2$. But $p$ is odd.
- Contradiction therefore the statement is true.

---

## Lumo's Mistakes (Again)

- TO-DO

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

## Tooling

- AI
    - Proton Lumo for experiments
    - DeepSeek for helping me
- Marp
    - For creating the presentation from an `MD` file
- AIGest
    - For ingesting the presentation and project data into DeepSeek
- Nix Flakes
    - For the dev environment everything was written and tested in
- Numtide's `flake-utils`
    - For managing the flake

---

## Citations

TO-DO
