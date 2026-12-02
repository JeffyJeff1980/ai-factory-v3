# Impact analysis report template

Copy this structure. Replace braces with content. Keep all 16 headings in both tiers. In the COMPACT tier, replace an empty section with one line naming what was searched. Cite impact IDs instead of repeating text. Never include secret values.

Report ID: `IA-{yyyymmdd}-{short-name}`. Mode: `ASSESS | BOUND | VERIFY`. Tier: `FULL | COMPACT`.

## 1. Executive summary
{3 to 6 lines: the change, the headline risks (IDs), the overall risk, the recommendation, and the single most important precaution.}

## 2. Scope of the requested change
| Change point | Kind (symbol, page, config, DB object, contract, rule) | Location | Known or unknown |
|---|---|---|---|
| {name} | {kind} | {path and member} | {known / unknown} |

Non-goals and exclusions: {what the change will not touch}.

## 3. Direct impacts
{IDs and one-line effect for impacts at the change points themselves.}

## 4. Indirect impacts
{IDs for callers, dependents, persisted data, downstream consumers reached through the change points.}

## 5. Affected files and components
| Path | Member or element | Relation (change point, caller, implementer, consumer, test, config) | Evidence | Impact IDs |
|---|---|---|---|---|

Web Forms impact (pages, masters, user controls, markup to code-behind to designer links, navigation and state):
{When the lifecycle trigger applied, paste here unchanged: the request-trace table, the WF-xx findings table and the `Lifecycle analysis:` line from the webforms-lifecycle-analysis skill. When not triggered: "Page lifecycle unaffected: {reason}".}

## 6. Dependency analysis
| From | To | Kind (call, project reference, assembly, config key, Session key, SQL object, job, service) | Evidence |
|---|---|---|---|

Searches performed, including negative results: {what was searched, where, what was found or "none"}.

## 7. Affected business rules
| Rule ID or path and heading | Status and version | Affected behavior | Relation (implemented, conflicts, undocumented, missing) |
|---|---|---|---|

If `docs/domain/` is absent: "Business impact unverified: no domain documentation found." Code-only behavior is listed as unverified.

## 8. Database impacts
| Object | Kind | Read or write | Change effect | Compatibility (additive, breaking) | Evidence | IDs |
|---|---|---|---|---|---|---|

Integrity, transaction and concurrency, performance, rollback and deployment order: {points with IDs}.
Not verified against a live database: {objects or consumers outside repository scripts and the recommended DBA checks}.

## 9. Security impacts
| Area (authentication, authorization, input validation, encoding, SQL construction, sensitive data, session, logging) | Effect | Evidence (file and key only, no secret values) | IDs |
|---|---|---|---|

## 10. Regression risks
| Existing behavior at risk | Why | Existing tests that cover or will break | IDs |
|---|---|---|---|

If no automated tests exist, say so here.

## 11. Risk classification (impact register)
Single source of truth. IDs: `IA-01` upward; Reviewer additions `IA-R01` upward.

| ID | Dimension | Impact | Severity | Status | Evidence or what would confirm it | Source (WF-xx, rule ID, none) |
|---|---|---|---|---|---|---|
| IA-01 | {technical / web forms / database / business / integration / security / regression} | {text} | {CRITICAL / HIGH / MEDIUM / LOW} | {CONFIRMED / SUSPECTED / UNKNOWN} | {reference} | {source} |

## 12. Recommended implementation precautions
| ID | Precaution | Applies to impact IDs |
|---|---|---|

Implementation boundaries (ASSESS mode, copied into the Developer assignment):
- In scope: {files and objects}
- Out of scope: {files and objects}
- Contracts to preserve: {signatures, result shapes, keys, IDs, config}
- Order and rollback: {deployment order, expand then contract, rollback step}
- Required checks: {build and markup-check commands from `.github/instructions/build-and-verify.instructions.md`, plus the tests below}
- Acceptance criteria: {AC1... each tied to impact IDs}

## 13. Recommended regression tests
| Priority (P1 to P3) | Scenario (including edge cases) | Level (unit, characterization, integration, manual) | Covers IDs | Exists today? |
|---|---|---|---|---|

Priority = severity x likelihood x how hard the failure is to detect, weighted by business criticality when documented (otherwise state "criticality unknown").

## 14. Assumptions and unresolved questions
| # | Assumption or question | Owner who can answer | Blocks which IDs or verdict |
|---|---|---|---|

## 15. Overall risk assessment
Overall risk: {CRITICAL / HIGH / MEDIUM / LOW}. Basis: {highest confirmed severity and any UNKNOWN that could be CRITICAL or HIGH}. This was static analysis; no code, database or application was run.

## 16. Go / No-Go recommendation
Recommendation: {GO | GO WITH CONDITIONS | NO-GO}. Conditions or resolution: {list}. Per-part verdicts when the request has independent parts: {part: verdict}.

Final line (exactly one):
`Impact analysis: {n} impacts (C/H/M/L) confirmed={a} suspected={b} unknown={c}; overall={LEVEL}; recommendation={GO|GO WITH CONDITIONS|NO-GO}`

---

## Role add-ons

### BOUND mode (Developer): boundary confirmation and report delta
| Item | Content |
|---|---|
| Allowed files | {list} |
| Forbidden files | {list} |
| Contracts preserved | {list} |
| Checks to run | {commands} |
| Report delta | {new impact, changed status or severity, or "none"; stop and escalate if HIGH or CRITICAL or the recommendation changes} |

### Impact closure table (Developer, after implementing)
| IA ID | Precaution applied | Evidence (diff, command, exit code) | Test added or run |
|---|---|---|---|

### VERIFY mode (Code Reviewer): risk closure
| IA ID | Status (Addressed, Partially addressed, Not addressed, Not applicable) | Evidence (inspected or supplied) | Gap |
|---|---|---|---|

New impacts found in the final revision: {IA-R01 and up in the register format, or "none"}.
Boundaries respected: {yes or the files outside scope}.
