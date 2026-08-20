# Thesis — Generative UI Runtime for Apple Platforms

**One-liner:** v0 for the Apple ecosystem — prompt → live, native, brand-correct
screens in under a second, shipped as data, exported as real SwiftUI.

**The bet:** the missing primitive is not the AI, it's the feedback loop. iOS
cannot execute generated Swift, so every codegen tool hands users a minutes-long
Xcode loop and the magic dies. Whoever owns "generated UI → live pixels in
<1s, on-device, App-Store-legal" owns the category. That is a systems +
design-engineering problem, not an ML problem — and it is already solved in
miniature in this repo (`KernelSpec` → runtime MSL compile → live render →
exported artifact).

---

## 1. The problem — real pain, both directions

### Brownfield (existing apps — the important half)

Teams with shipped iOS apps have a permanent backlog of **conversion surfaces**:
paywalls, onboarding, empty states, promos, seasonal/live-ops screens. These
surfaces share three properties that make them the wedge:

1. **They are design-heavy.** Each one is days of hand-tuned SwiftUI, motion,
   and material work — exactly the layer LLM codegen is worst at.
2. **They are iterated constantly.** Paywall A/B tests directly move revenue,
   yet every variant costs an App Store release: a 1–2 week cycle for what is
   content work.
3. **They are self-contained.** Low integration risk — the realistic adoption
   path into an existing codebase.

Proof of demand: Airbnb, Lyft, and Shopify each built in-house server-driven-UI
systems at eight-figure cost; RevenueCat built a business on SDUI for *one*
surface (paywalls). Mid-market teams can afford neither. Nobody has the
generative layer on top.

The brownfield killer requirement: generated screens must be composed from
**the team's own design system** — their tokens, their components, their brand.
Generic output is worthless to a shipped app. (Section 4.)

### Greenfield

Founders and indie devs going idea → App-Store-quality first build. Cursor and
Claude Code produce *correct* SwiftUI that looks generic and dead; Figma-first
flows lose all motion/material intent in translation. Time from idea to a
premium-feeling onboarding + paywall + home screen: weeks. Target: minutes.

---

## 2. Why this doesn't exist — three stacked gaps

1. **Execution gap.** The browser interprets; iOS compiles. Generated Swift
   cannot run on device. The only sub-second path is *interpretation*: the AI
   emits a data spec, a shipped native renderer maps it to real SwiftUI at
   runtime. (Dylib hot-injection is a dev-only escape hatch; never ships.)
2. **Verification gap.** LLM-emitted Swift can't be validated without a
   compile, so errors surface late and slow. LLM-emitted *specs against a
   schema* validate in microseconds, repair deterministically, and cannot
   crash the renderer. The spec is not a compromise — it is the correct
   interface to the model.
3. **Taste gap.** Valid generated UI is still gray and lifeless. Motion,
   shader surfaces, palette systems, and type rhythm as **first-class spec
   primitives** make output premium *by construction*, not by prompt luck.
   This repo's Metal engine is that layer, already working end-to-end.

Same-shaped loop, one level up: `spec → validate → render live → export source`.

---

## 3. Product — one data model, three consumers

```
prompt ──▶ ScreenGenerating            (rule-based now → LLM later; same protocol)
              │ emits
              ▼
        ScreenSpec                     (Codable node tree: stacks, text, cards,
              │                         buttons, shader surfaces, design tokens —
              │                         schema-validated, seeded, deterministic)
              ├────────▶ SpecRenderer  — SwiftUI interpreter → pixels <100ms
              ├────────▶ Exporters     — real SwiftUI source + .metal (no lock-in)
              └────────▶ SDK           — same interpreter embedded in customer
                                         apps; specs served OTA (data, not code)
```

- **Studio (Mac app).** Prompt, iterate live in a device frame, tune via
  controls, export. The tool design engineers open daily.
- **SDK (SwiftPM package).** The interpreter shipped inside customer apps.
  Generated surfaces served over the air: instant A/B variants, live-ops
  screens, eventually personalized-per-user UI. This is where recurring
  revenue and the data moat live.
- **Export.** Every spec emits compilable SwiftUI + Metal the team owns.
  Kills the walled-garden objection that murders SDUI startups.

**App Store compliance (guideline 2.5.2):** specs are data interpreted by
shipped native code — the same legal footing as RevenueCat paywalls and every
production SDUI system. No downloaded executable code, ever.

---

## 4. Brownfield differentiator — brand ingestion

Point the Studio at an existing Xcode project. It extracts a **Brand Manifest**:

- design tokens (colors, type scale, spacing, radii) from asset catalogs and
  token files;
- the team's component vocabulary via lightweight annotations (Code-Connect-
  style mapping: `PrimaryButton` ↔ spec node `button(style: primary)`).

Generation then composes *their* system — their button, their card, their
palette — with the generative layer adding what they don't have: motion,
shader material, layout variants. Output passes design review because it is
built from design-review-approved parts.

This is the moat compounding loop: every team that maps its design system
deepens a corpus of component mappings + accepted/rejected specs that no
foundation-model vendor and no Apple tools team possesses.

---

## 5. Why not Apple / why not Cursor

- **Apple:** tools org and ML org are separate and slow at exactly this seam —
  Swift Assist was announced WWDC24 and shipped late and thin. Apple also has
  no incentive to build OTA UI delivery that routes around its release
  culture. When this workflow matters to them, they buy the team that owns it.
- **Cursor / Claude Code / Copilot:** compete on code correctness, not on the
  live loop or on taste. They have no runtime, no renderer, no design-system
  ingestion, no OTA story. They are complements — code-mode churns out the
  logic; this owns the surfaces users actually see.
- **v0 / Lovable:** web-only; the browser was their free interpreter. This is
  the same product thesis where the interpreter has to be *built* — that's
  the barrier and therefore the business.
- **Play:** design tool for hand-building SwiftUI; not AI-first, no brownfield
  SDK, no OTA. Validates the "native design tool" market exists.

---

## 6. Business model

- **Studio seats** — $30–60/seat/mo (v0/Figma-adjacent pricing), indie tier
  cheaper. Greenfield entry point.
- **SDK** — usage-based on monthly active devices (RevenueCat-proven model),
  free below a floor. Brownfield expansion + recurring core.
- **Enterprise** — design-system ingestion, private model endpoints, SSO.

Land greenfield with the Studio, expand brownfield with the SDK. The paywall
surface alone has a proven willingness-to-pay (RevenueCat's entire business).

---

## 7. Fundable-prototype milestones

- **M0 — done (this repo).** Shader engine: spec → runtime MSL compile → live
  render → export + GPU tests. De-risks the taste layer and proves the loop.
- **M1 — Generative screens (2–3 wk).** `ScreenSpec` node tree + tokens;
  `SpecRenderer` interpreter; two product shader kinds (aurora hero, shimmer
  skeleton); rule-based `ScreenGenerating`; SwiftUI exporter. Tests: schema
  round-trip, generator determinism, offscreen render of every template,
  exported source compiles via `swiftc`.
- **M2 — Brownfield ingestion (2–3 wk).** Brand Manifest extraction from a
  real OSS iOS app (tokens + annotated components); generation emits their
  system. *This is the demo that separates us from every toy.*
- **M3 — Real model (1–2 wk).** LLM behind `ScreenGenerating` with
  schema-constrained output + deterministic repair loop. Measure: % valid
  specs first-try, p50 prompt→pixels.
- **M4 — SDK + OTA (2–3 wk).** Interpreter as SwiftPM package in a demo host
  app; two paywall variants served over the air; flip variants live on a
  physical device during the pitch.

**The 3-minute VC demo (end of M4):** open a real existing app → ingest its
brand → "spring-sale paywall, premium, subtle motion" → it renders live on an
iPhone in their brand in ~1s → ship variant B over the air, no release → ⌘E
exports the SwiftUI+Metal source. Greenfield, brownfield, and no-lock-in in
one continuous take.

**Metrics that matter:** prompt→pixels p50 (<1s), % schema-valid generations,
time-to-first-branded-screen for a new codebase (<30 min), weekly generated-
screens-shipped per design partner.

---

## 8. Risks — engineering-review honest

| Risk | Mitigation |
|---|---|
| Interpreter expressiveness ceiling ("can't build my screen") | Wedge surfaces are structurally simple; custom-component escape hatch (M2) covers the rest; export means nobody is trapped. |
| LLM emits garbage specs | Schema validation + deterministic repair + seeded fallbacks; renderer total (cannot crash on any valid spec). |
| Apple platform/policy shift | Specs are data (2.5.2-clean, RevenueCat precedent); export path survives any policy world. |
| SDUI-startup graveyard pattern | They sold lock-in runtimes; we sell generation + export. The runtime is the demo, the code is yours. |
| Solo capacity | Milestones are sequenced vertical slices, each independently demoable; M0 already done. |

---

## 9. Endgame

Design partners (M2+) → seed on the M4 demo + usage, or acquisition by the
platform owner of the workflow. Either outcome is downstream of the same
asset: the team that built the generative UI runtime for Apple platforms.
Build the thing Apple will need and cannot organizationally produce in time.
