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
    - Write a short, rigorous proof and a complete Lean4 proof with no sorry, of the following theorem: For every integer $n$, if $12$ divides $n^2$, then $12$ divides $n$.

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

## Smarter than Lumo?

- This version of Lumo clearly isn't well trained enough on things like this.
- Let's see what happens if we use a better model.
- Let's ask `DeepSeek` (with `DeepThink` and `Search` off):
    - Prove concisely that in any finite simple graph where every pair of vertices has exactly one common neighbor, there must be a vertex adjacent to all other vertices. Cite standard lemmas or theorems to keep the proof brief.

---

<!--
DeepSeek's Proof
-->

![w:600](img/dsf1.png) ![w:600](img/dsf2.png)

<style scoped>
p {
  display: flex;
  justify-content: center;
  gap: 30px;
}
</style>

---

<!--
DeepSeek's Citations
-->

![w:1200](img/dsf3.png)

---

## DeepSeek's Mistakes

- The Bacsó and Tuza (1990) theorem cited by DeepSeek is actually a theorem by Seinsche (1974)
- Completely different theorems
- He also assumed that vertices $x$ and $c$ aren't neighbours, and in the next clause said they were.
- And he never used finiteness in his proof. Thus making his proof incorrect.

---

## Caveats on the Mistakes

- The models were hindered by lack of ability to search the internet
- And the models themselves were worse than the frontier models
- But for complex proofs with large context windows, similar issues would arise in frontier models

---

## Why Lean4?

- Built on Dependent Type Theory
- Has a small trusted kernel
- Every step is machine-checked
- Rich mathematical library (`Mathlib`) and generally a rich ecosystem
- Turing complete programming language

---

## Issues with Lean4

- Lean4 simply proves the validity of your code
- It does not check whether it is readable, related to what you're proving, or faithful
- As such, Lean4 is a verifying tool, but someone must verify the tool itself

---

## Curry-Howard Correspondence

- Logic and programming are two views of the same structure

| Logic                  | Type Theory   |
| ---------------------- | ------------- |
| Proposition/Definition | Type          |
| Proof                  | Program       |
| Implication            | Function      |
| Proof checking         | Type Checking |

- If a Lean program type-checks with no `sorry`, the proof that Lean checked is almost certainly valid.

---

## Dependency Graphs

- Are directed graphs where **`A -> B`** means "`A` depends on `B`"
- They are acyclic (but not necessarily trees)
- Directed Acyclic Graphs (DAGs)
- Used in package managers, directory graphs, and more.

---

## Mapping Proof Concepts to DAGs

| Proof Elements | Logic                   | Type Theory   | DAG                         |
| -------------- | ----------------------- | ------------- | --------------------------- |
| Axiom          | Proposition/Definition  | Type          | Base Node (no dependencies) |
| Definition     | Proposition/Definition  | Type          | Any Node                    |
| Theorem        | Proof (based on Axioms) | Program       | Any Node                    |
| \_             | Implication             | Function      | Any Node                    |
| \_             | Proof checking          | Type Checking | Any Node                    |

(how to incorporate strategies (like by contradiction or pigeonhole principle))

---

## Splitting a Proof into a Graph

- Break a monolithic proof into **atomic claims** (lemmas, definitions, axioms)
- Each atomic claim becomes a **node**
- Each citation between claims becomes a **directed edge**
- Reviewing one giant 300-line proof becomes reviewing small, isolated nodes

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
    - Proton Lumo and DeepSeek for experiments
    - Google Gemini for helping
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
