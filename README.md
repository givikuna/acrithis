# Acrithis

<!--
<a href=""><img src="" alt="" width="30" height="30" /></a>
-->

**Acrithis** (named after <a href="https://wiki.warframe.com/w/Acrithis">Acrithis herself</a>) is a formally verified theorem database for eliminating AI hallucinations in mathematical proofs.
It achieves this by grounding every axiom and theorem in a trusted content-addressed store inspired by the <a href="https://nix.dev/manual/nix/2.24/store/">nix store</a>.

### Technologies:

<a href="https://rust-lang.org/"><img src="https://raw.githubusercontent.com/graydon/rust-www/gh-pages/logos/rust-logo-256x256.png" alt="Rust" width="30" height="30" /></a>
<a href="https://lean-lang.org/"><img src="https://leodemoura.github.io/static/etaps2026/lean-logo.png" alt="Lean4" width="30" height="30" /></a>
<a href="https://nixos.org/"><img src="https://upload.wikimedia.org/wikipedia/commons/2/28/Nix_snowflake.svg?utm_source=en.wikipedia.org&utm_campaign=index&utm_content=original" alt="Nix" width="30" height="30" /></a>

<!--
<a href=""><img src="" alt="" width="30" height="30" /></a>
-->

## Methodologies

The idea is to split up a proof into a set of dependencies in Lean into a Merkle Dependency Graph.

This splits up into three kinds of vertices, theorems, axioms, and definitions.

Definitions are like refinement/liquid types, sometimes full Martin-Löf types.
Theorems are Lean programs, and axioms are postulated terms (this is the right term, I believe).

...

## COPYRIGHT NOTE:

The name of this project is `Acrithis`, in reference to Acrithis from the video game, Warframe by Digital Extremes.
The copyright to this name is not mine, and I am not affiliated with Digital Extremes in any form.
The name simply pays homage to their work and does not attempt, or want to, pertain to Digital Extremes in any form besides paying homage to the character.
