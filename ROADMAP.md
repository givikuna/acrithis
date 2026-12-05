# Roadmap

This is the roadmap document that explains what is expected BEFORE each version actually exists.

## Status Legend

🟢 Done
🟡 In Progress
🔵 Planned
⚪ Idea / Untimed

## v0.0.1.x 🟡

- [x] Set up Nix Flake
- [x] Set up dev environment (including VSCode)
- [x] Basic directory structure
- [ ] Needs a way to be able to be set up declaratively
- [x] Needs a hashing system
- [ ] Design a basic SQLite Wrapper
    - [ ] Uses a JSON for defining the Nodes (makes it easier to store proofs).
    - [x] Enforces DAG
    - [ ] Has a proper Schema system
- [ ] Design basic Acrithis CLI
- [ ] Integrate all of these systems
- [ ] Integrate <a href="https://github.com/tonyd33/editorenv">editorenv</a> for editor config

## v0.0.2.x 🔵

- [ ] Write first human axioms (Modus Ponens, Set Theory, ...)
- [ ] Set up a proper way for Lean programs to read from each other
- [ ] Needs a way to format the Lean programs to always have the same string for the same program (no random whitespaces, so on)
- [x] Proper Error System

## v0.0.3.x 🔵

- [ ] Create a methodology for allowing AI Agents to connect to Acrithis DB
- [ ] Create prompts for Agents (local and otherwise) to use when using Acrithis for their math proofs.

## v0.0.4.x 🔵

- [ ] Declarative setup
- [ ] Rollback system

## v0.0.5.x 🔵

- [ ] WebUI for easy usage

## v0.0.6.x 🔵

- [ ] Remake declarations to use Nix instead of JSON (for lean program definitions)

## v0.0.7.x 🔵

- [ ] Fully Unit and Integration tested

## Parking Lot ⚪

- [ ] Find a way to sandbox AI agents
- [ ] Need a clean and easy way to store packages in the backend (could just use the `nix` language and derive statically)
- [ ] Need to find the right AI agent for this
- [ ] Need proper prompting strategies to force the model to generate the right output
- [ ] How to deal with different axiomatic frameworks and possible conflicts between them? Maybe some weird universe splitting?
