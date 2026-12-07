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
- This is actually disprovable with a counterexample:
    - $n = 6$: $12 \mid 36$, but $12 \nmid 6$

<style scoped>
ul {
  font-size: 0.9em;
  line-height: 1.45;
}
li {
  margin-bottom: 0.45em;
}
</style>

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
- `have 12_eq` is also a syntax error, as identifiers can't start with a digit.
- `contradiction h2 h2'` references variable `h2'`, but it is never declared.
- Yet Lumo claims that this is a perfectly valid proof.

---

## Smarter than Lumo?

- This version of Lumo clearly isn't well trained enough on things like this.
- Let's see what happens if we use a better model.
- Let's ask `DeepSeek` (with `DeepThink` and `Search` on):
    - Write a completely self-contained Lean4 file (no imports, no `Mathlib`, no `sorry`) that defines the real numbers, defines what it means for a real number to be irrational, and proves that $\sqrt2$ is irrational. The file must compile with zero errors in stock Lean4.

---

## DeepSeek's Response

```Lean
structure MyRat where
  num : Int
  den : Nat

inductive Real : Type where
  | ofRat : MyRat → Real
  | sqrt2 : Real

namespace Real

    def Irrational (x : Real) : Prop :=
        ∀ q : MyRat, x ≠ ofRat q

    theorem sqrt2_irrational : Irrational sqrt2 := by
        intro q h
        cases h

end Real
```

<!--
This comment is me trying to figure out what the above code does
DeepSeek is confusing me

`inductive Real` means Real acts like a typed union (like a Sigma type?)

ofRat is of type MyRat -> Real
sqrt2 is of type Real

In TypeScript it'd be like (I think):

```TypeScript
class OfRat {
    readonly tag = "ofRat";
    constructor(public value: myRat) {}
}

class Sqrt2 {
    readonly tag = "sqrt2";
}

type Real = OfRat | Sqrt2;

const ofRat : (q: MyRat) => Real = (q: MyRat): Real => new OfRat(q);
const sqrt2 : Real=              = new Sqrt(2);
```

So `sqrt2` is like a tag?

The Namespace works like an `impl`, or just any language that allows you to add a namespace on top of an existing type.
Doesn't seem too confusing there.

Irrational then acts like a type constructor, taking in a `Real` x and returning a type.
`x` is more like a type variable, this is harder to map because types in Lean are first-class.

Lean reduces Irrational sqrt2 to ∀ q : MyRat, x ≠ ofRat q
That to ∀ q : MyRat, x ≠ ofRat q
That becomes ∀ q : MyRat, sqrt2 ≠ ofRat q
That becomes ∀ q : MyRat, (sqrt2 = ofRat q) → False
Then assigns q to be of type MyRat and h to be of type sqrt2 = ofRat q

And then tries to run all the cases of `h`, which is that sqrt2 = ofRat q, which is supposed to be false, as they aren't supposed to be equal.

This is true, they aren't equal.

So, it comes out to be true.
```

-->

---

## DeepSeek's Mistake

- This compiles in stock lean4 with zero errors and no `sorry`
- And yet, it proves nothing
- Instead of constructing real numbers, it defines a two-variant enum of either `ofRat q` or a label `sqrt2` with no properties whatsoever
- `cases h` immediately discharges the proof.
- You could rename `sqrt2` to `fifteen` and it'd now say that $15$ is irrational

---

## Autoformalization Drift

- **Autoformalization**: translating informal natural-language math into formal code (e.g., Lean 4)
- **Drift**: occurs when the formal statement silently diverges from the mathematical intent
- Two failure modes we just saw:
    - **Hallucinated proof** (Lumo): invents lemmas, fails to compile
    - **Useless compilation** (DeepSeek): compiles cleanly, but proves a trivial or altered claim
- Drift is the harder danger — the kernel stays green while the math is wrong

---

## Caveats on the Mistakes

- The models used here are not frontier models and are working on simpler questions
- However, frontier models on large enough problems on monolithic formalizations can make similar mistakes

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
- It can prove useless truths

---

## Dependency Graphs

- Are directed graphs where **`A -> B`** means "`A` depends on `B`"
- They are acyclic (but not necessarily trees)
- Directed Acyclic Graphs (DAGs)
- Used in package managers, directory graphs, ASTs/CSTs, and more.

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
    - Theorems (including Proof Strategies, as they're higher order theorems in DTT)

<!--

---

## Full Mapping

| Proof Element  | Logic              | Type Theory            | DAG                 |
| :------------- | :----------------- | :--------------------- | :------------------ |
| **Axiom**      | Postulate          | Postulated Term        | Base Node (depth 0) |
| **Definition** | Term / Predicate   | Type or Function       | Node                |
| **Theorem**    | Proven Claim       | Program (term of Type) | Node                |
| **Proof**      | Claim Being Proven | Program (term of Type) | Top Node            |
| **Strategy**   | Proof Pattern      | Higher-Order Function  | Node                |

-->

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

- Core node kinds:
    - **Axiom**: Postulated term (_human-only_)
    - **Definition**: Named type, predicate, or term (`Even`, `Irrational`)
    - **Theorem**: Lean 4 proof program
    - **Strategy**: Reusable higher-order proof pattern
- Each node carries:
    - `source.lean` (machine-checked) + `doc.tex` (human-readable)
    - Typed `dependencies` (`uses` / `extends`), `lean_version`, and `hash`

---

## Avoiding Reproving with a Seed

- Starting from an empty store creates a **cold-start problem** — every proof would rebuild basic math from scratch
- Solution: **seed the database** with a trusted, pre-verified foundation (e.g., core `Mathlib` definitions and theorems)
- Seeded nodes enter as `verified` with fixed, known hashes
- Blocks definition cheating (like DeepSeek's fake `Real`):
    - Reusing seeded `ℝ` and `Irrational` matches a **known hash**
    - Swapping in a fake definition creates a new, **`unverified` node** flagged for human audit

<!--

---

## Definitions as Types

- In Lean 4, definitions are Types and Predicates (`def Even`, `def Irrational`)
- Why they **must** live in the DAG:
    - Remember: _Lean compiling doesn't guarantee faithfulness_
- Putting definitions into the store as hashed nodes fixes this:
    - Every theorem's hash commits to the exact definitions it uses
    - Swapping in a fake definition produces a new, **unverified** hash

-->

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

- A cryptographic hash (`BLAKE3`) fingerprints a node's exact syntactic content:
    - `node_type`, `lean_version`, `source.lean`, and sorted dependencies
- Storage metadata (`name`, `created_at`, `created_by`, `tags`, `trust_level`) is excluded from this
- `doc.tex` is also excluded from this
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
- A cycle is not going to happen without a hashing algorithm collision, which a program can easily detect and stop

---

![w:1300](svg/gen/circhashpar.svg)

---

## The Harness

- Model generates a proof and decomposes it into atomic natural-language nodes
- Formalizes each node into Lean 4 (`source.lean`)
- So we get two kinds of nodes after each proof:
    - **Known Nodes**: hash matches an existing verified node
    - **New Nodes**: hash not in the store (inserts as `unverified`)

---

## Caveat about New Nodes

- **Known Nodes** can get marked as **New Nodes** if their `source.lean` files are slightly different (even if they do the same thing).
- As such, an LLM or a human would have to find that out in the database.
- Given tools and a GUI for this, as well as checking the `doc.tex` to see if the proof makes sense and then reading the `source.lean` to check for autoformalization drifting makes this job easier.
- You could also reduce a lean program to its normalized kernel expression to have a higher likelihood of the same mathematical meaning being caught easier.
- Although this is still not guaranteed

---

## The Human Verification

- The full proof DAG renders in a GUI with **Known** vs **New** nodes highlighted
- Humans only audit the small isolated set of new nodes (never monoliths)
- Other AI models can help in verifying things
- Privilege Separation
    - AI can only append `unverified` theorems, strategies, and definitions
    - It can **request** to append axioms
    - Only humans can add `Axiom` nodes or promote a node to `verified`

---

## Conclusion

- **Verification alone isn't enough**
- **Decompose to audit**
- **Trust via Merkle hashing**
- **Humans stay in control**

---

## Tooling

- AI
    - For experiments & dev: Proton Lumo, DeepSeek, Google Gemini
- Marp
    - For creating the presentation from an `MD` file
- Pup
    - For generating the SVGs from `HTML`
- Nix Flake
    - For the dev environment everything was written and tested in

---

## Citations

- **Lean 4**: de Moura & Ullrich (2021), _The Lean 4 Theorem Prover and Programming Language_ (CADE 28), `lean-lang.org`
- **Nix**: Dolstra (2006), _The Purely Functional Software Deployment Model_; Nix Reference Manual, `nix.dev/manual/nix/latest/store/`
- **BLAKE3**: O'Connor, Aumasson, Neves, & Wilcox-O'Hearn (2020), _BLAKE3: One function, fast everywhere_, `github.com/BLAKE3-team/BLAKE3-specs`
- **Merkle**: Merkle (1988), _A Digital Signature Based on a Conventional Encryption Function_ (CRYPTO '87), LNCS 293, pp. 369-378
- **DeepSeek**: DeepSeek-AI (2026), _DeepSeek_, `chat.deepseek.com`
- **Proton Lumo**: Proton AG (2026), _Proton Lumo_, `lumo.proton.me`

<style scoped>
ul {
  font-size: 0.72em;
  line-height: 1.45;
}
li {
  margin-bottom: 0.45em;
}
</style>

---

## Thank You

Questions?
