# screen-generation — Spec Delta

## ADDED Requirements

### Requirement: Generators emit interactive flows

`ScreenGenerating` SHALL gain flow output: `generate(prompt:)` returns a
`FlowSpec` whose interactions make the prototype operable — onboarding
prompts yield a multi-step directed flow, player prompts yield a working
play/pause state variant, storefront prompts yield card → detail pushes.
Determinism and keyword routing requirements apply unchanged to flows.

#### Scenario: Onboarding prompt yields a directed flow

- **WHEN** the prompt "calm meditation onboarding" is generated
- **THEN** the flow contains at least two screens with a tap interaction
  routing from the first to the second

### Requirement: Generated flows are valid state machines

Every flow the generator emits SHALL pass flow validation: all routes
resolve, all screens are reachable, all referenced state variables are
declared.

#### Scenario: Seeded prompt corpus validates

- **WHEN** flows are generated for the seeded prompt corpus
- **THEN** `validate()` returns no errors for every flow
