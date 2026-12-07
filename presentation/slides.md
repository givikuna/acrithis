---
marp: true
paginate: true
---

## Decomposing Proofs into Dependency Graphs and Its Use Cases

- By: Givi Tsvariani
- For: Math495 - AI Tools in Mathematics
- Professor: Lisa Carbone
- Fall Semester, 2026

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
    - An AI could define `def Irrational (x : ℝ) := True` and "prove" anything, despite it not proving anything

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

- This is actually disproven, and not actually provable, yet Lumo tries to prove it. And fails.
- There is no such thing as `Not_dvd_of_not_dvd` in `Mathlib`.
- `n²` isn't valid Lean syntax, it must be `n ^ 2`.
- `have 12_eq` is also a syntax error, as identifiers can't start with a digit.
- `contradiction h2 h2'` references a `h2'`, a variable it never declared.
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

<!--
![w:1200](img/dsf3.png)
-->

"Citations used:

- Diameter $\leq 2$: immediate
- $P_4$-free: Bacsó-Tuza / standard cograph characterization (a graph is $P_4$-free iff every induced subgraph with $\geq2$ vertices is disconnected or its complement is disconnected)
- $C_4$-free: unique common neighbour rules out $4$-cycles
- Trivially perfect graphs = $\{P_4,C_4\}$-free, any every connected trivially perfect graph has a universal vertex (standard; see Golumbic, Algorithmic Graph Theory and Perfect Graphs, or Brandstadt-Le-Spinrad, Graph Classes: A survey).

The desired vertex is the universal guaranteed by the trivially perfect characterization."

\- DeepSeek's Citations

---

## DeepSeek's Mistakes

- The Bacsó and Tuza (1990) theorem cited by DeepSeek is actually a theorem by Seinsche (1974)
- Completely different theorems
- It also assumed that vertices $x$ and $c$ aren't neighbours, and in the next clause said they were.
- And it never used finiteness in its proof. Thus making its proof incorrect.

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

<!--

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

-->

---

## Issues with Lean4

- Lean4 simply proves the validity of your code
- It does not check whether it is readable, related to what you're proving, or faithful

---

## Dependency Graphs

- Are directed graphs where **`A -> B`** means "`A` depends on `B`"
- They are acyclic (but not necessarily trees)
- Directed Acyclic Graphs (DAGs)
- Used in package managers, directory graphs, and more.

---

![w:1300](svg/gen/dagex1.svg)

---

## Mapping Proof Concepts to DAGs

- Every node would hold 2 things:
    - ID
    - Payload (Lean4 program)
- Base Nodes are axioms
- Everything else relies upon the Base Nodes
    - Definitions
    - Theorems (including Proof Strategies (as they're higher order theorems in DTT))

---

## Full Mapping

| Proof Element  | Logic              | Type Theory            | DAG                 |
| :------------- | :----------------- | :--------------------- | :------------------ |
| **Axiom**      | Postulate          | Postulated Term        | Base Node (depth 0) |
| **Definition** | Term / Predicate   | Type or Function       | Node                |
| **Theorem**    | Proven Claim       | Program (term of Type) | Node                |
| **Proof**      | Claim Being Proven | Program (term of Type) | Top Node            |
| **Strategy**   | Proof Pattern      | Higher-Order Function  | Node                |

<!--

| Proof Elements   | Logic                   | Type Theory   | DAG                         |
| ---------------- | ----------------------- | ------------- | --------------------------- |
| Axiom            | Proposition/Definition  | Type          | Base Node (no dependencies) |
| Definition       | Proposition/Definition  | Type          | Any Node                    |
| Theorem          | Proof (based on Axioms) | Program       | Any Node                    |
| Proof Strategies | Theorems                | Program       | Any Node                    |
| \_               | Implication             | Function      | Any Node                    |
| \_               | Proof checking          | Type Checking | Any Node                    |

-->

---

## Splitting a Proof into a Graph

- Break a monolithic proof into **atomic claims** (lemmas, definitions, axioms)
- Each atomic claim becomes a **node**
- Each citation between claims becomes a **directed edge**
- Reviewing one giant 300-line proof becomes reviewing small, isolated nodes

---

## $n^2$ is even, therefore $n$ is even

- Thm: For any $n\in\mathbb Z$, if $n^2$ is even, then $n$ is even.
- Contrapositive: if $n$ is odd, then $n^2$ is odd.
- Suppose $n$ is odd. Then $n=2k+1$ for some $k\in\mathbb Z$.
- $n^2=(2k+1)^2=4k^2+4k+1=2(2k^2+2k)+1$
- Since $2k^2+2k\in\mathbb Z$, $n^2$ is odd.
- By contraposition, $n^2$ being even implies $n$ is even.

---

## As a graph

![w:1300](svg/gen/n2even-neven.svg)

---

## $\sqrt{2}$ Irrationality

- **Thm:** $\sqrt{2}$ is irrational
- Assume $\sqrt{2}$ is rational. By lowest terms, $\sqrt{2} = \frac{p}{q}$ with $p, q \in \mathbb{Z}$, $q \neq 0$, and $\gcd(p, q) = 1$.
- Squaring gives $2 = \frac{p^2}{q^2} \implies p^2 = 2q^2$, so $p^2$ is even.
- By the previous theorem proven ($n^2 \text{ even} \implies n \text{ even}$), $p$ is even: $p = 2k$ for some $k \in \mathbb{Z}$.
- Substituting gives $4k^2 = 2q^2 \implies q^2 = 2k^2$, so $q^2$ is even — hence $q$ is even (reusing the same theorem).
- Now $2 \mid p$ and $2 \mid q$, contradicting $\gcd(p, q) = 1$.
- Therefore, $\sqrt{2}$ is irrational.

---

## As a graph

![w:1300](svg/gen/root2irrat.svg)

---

## Automation

- Hand-graphing toy proofs is easy.
- But large proofs can span **hundreds of lemmas**
- An LLM can draft the proof, break it into atomic claims, and formalize each node in Lean4.
- Notice what happened in Example 2: `n² even → n even` was reused, not reproven.
- To make reuses trustworthy across AI runs, we need a verifiable database.

---

## Database Model

- Every entry is an immutable, append-only Node
- Core node kinds:
    - **Axiom**: Postulated term (_human-only_)
    - **Definition**: Named type, predicate, or term (`Even`, `Irrational`)
    - **Theorem**: Lean 4 proof program
    - **Strategy**: Reusable higher-order proof pattern
- Each node carries:
    - `source.lean` (machine-checked) + `doc.tex` (human-readable)
    - Typed `dependencies` (`uses` / `extends`), `lean_version`, and `hash`

---

## Definitions as Types

- In Lean 4, definitions are Types and Predicates (`def Even`, `def Irrational`)
- Why they **must** live in the DAG:
    - Remember: _Lean compiling doesn't guarantee faithfulness_
- Putting definitions into the store as hashed nodes fixes this:
    - Every theorem's hash commits to the exact definitions it uses
    - Swapping in a fake definition produces a new, **unverified** hash

---

## Example of a Proof as a Node in JSON

```
{
    "name": "n2_even_imp_n_even",
    "node_type": "theorem",
    "lean_version": "leanprover/lean4:v4.16.0",
    "lean_source": "theorem n2_even_imp_n_even (n : ℤ) ...",
    "doc_tex": "If $n^2$ is even, then $n$ is even...",
    "dependencies": [
        { "to_hash": "7c9e...", "role": "uses" },
        { "to_hash": "4e11...", "role": "uses" }
    ],
    "trust_level": "unverified"
}
```

---

## Hashing a Node

- A cryptographic hash (`BLAKE3`) fingerprints a node's exact semantic content:
    - `name`, `node_type`, `lean_version`, `source.lean`, `doc.tex`, and sorted dependencies
- Storage metadata (`created_at`, `created_by`, `tags`) is excluded from this
- Same content $\implies$ **same hash** $\implies$ **same path**:
    - `store/<aa>/<full-hash>/`
- Directly inspired by the Nix store - identical subproofs deduplicate automatically
- However, different hashes could still be mathematically identical (more on this later).

---

## Merkle DAG

- A DAG where each node's hash includes its dependencies' hashes
- Changing any leaf (an axiom or definition) cascades upward, changing every hash above it
- A theorem's single hash transitively commits to its entire proof tree

---

## Merkle DAG Example

![w:1300](svg/gen/merkledag1.svg)

---

## The Merkle Property Consequences

- **Tamper-evidence**: alter any dependency, and the top theorem's hash breaks immediately (at rehash)
- **Deduplication**: proofs of the same lemma (with the same source files) collapse into one stored node
- **Content-addressed lookup**: $O(1)$ fetch at `store/<aa>/<hash>/`

<!-- - **Partial verification**: verifying a theorem only requires its local transitive closure -->

---

## Acyclicity is Structural

- To insert `A` depending on `B`, `B`'s hash must exist
- `A`'s hash depends on `B`'s hash
- So `B` cannot later depend on `A` without changing `A`'s hash -> circular
- A cycle requires a circular hash, which is impossible without a hashing algorithm collision

---

![w:1300](svg/gen/circhashpar.svg)

---

## The Harness

- Model generates a proof and decomposes it into atomic natural-language nodes
- Formalizes each node into Lean 4 (`source.lean` + `doc.tex`)
- So we get two kinds of nodes after each proof:
    - **Known Nodes**: hash matches an existing verified node
    - **New Nodes**: Hash not in the store (inserts as `unverified`)

---

## Caveat about New Nodes

- **Known Nodes** can get marked as **New Nodes** if their `source.lean` or `doc.tex` files are slightly different (even if they do the same thing)
- As such, an LLM or a human would have to find that out in the database
- For this, we would allow an MCP server (and a GUI for humans) for searching through the database
- Given tools for seeing if any node can be re-used rather than making a new node (to avoid duplication further)

---

## The Human Verification

- The full proof DAG renders in a GUI with **Known** vs **New** nodes highlighted
- Humans only audit the small isolated set of new nodes (never monoliths)
- Other AI models can run a first-pass semantic check on `doc.tex` vs `source.lean`, and also compare to existing nodes
- Privilege Separation
    - AI can only append `unverified` theorems and strategies
    - Only humans can add `Axiom` nodes or promote a node to `verified`

---

## Tooling

- AI
    - For experiments & dev: Proton Lumo, DeepSeek, Google Gemini
- Marp
    - For creating the presentation from an `MD` file
- Pup
    - For generating the SVGs from `HTML`
- AIGest
    - For ingesting the presentation and project data into DeepSeek
- Nix Flakes
    - For the dev environment everything was written and tested in
- Nushell
    - For automating the actual `marp` and `pup` pipeline for the slideshow

---

## Citations

- **Lean 4**: de Moura & Ullrich (2021), _The Lean 4 Theorem Prover and Programming Language_ (CADE 28), `lean-lang.org`
- **Nix**: Dolstra (2006), _The Purely Functional Software Deployment Model_; Nix Reference Manual, `nix.dev/manual/nix/latest/store/`
- **BLAKE3**: O'Connor, Aumasson, Neves, & Wilcox-O'Hearn (2020), _BLAKE3: One function, fast everywhere_, `github.com/BLAKE3-team/BLAKE3-specs`
- **Merkle**: Merkle, R. C. (1988). A Digital Signature Based on a Conventional Encryption Function. Advances in Cryptology — CRYPTO '87, LNCS 293, 369-378. Springer.
- **DeepSeek**: DeepSeek-AI (2026), _DeepSeek_ (no DeepThink/Search), `chat.deepseek.com`
- **Proton Lumo**: Proton AG (2026), _Proton Lumo (Apertus)_, `lumo.proton.me`

<style scoped>
ul {
  font-size: 0.72em;
  line-height: 1.45;
}
li {
  margin-bottom: 0.45em;
}
</style>
