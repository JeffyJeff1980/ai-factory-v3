---
name: impact-analysis
description: Read-only pre-change impact analysis for legacy VB.NET, ASP.NET Web Forms, .NET Framework 4.8 and SQL Server applications. Produces an evidence-based blast-radius report (technical, Web Forms, database, business, integration, security, regression) with risk ratings and a Go / No-Go recommendation before code is written. USE FOR - "what will this change break", "is it safe to rename, drop, refactor or change X", "regression risk of this fix", assessing a feature, bug fix, shared method, interface, stored procedure, column or business-rule change before implementation, and checking that a finished change closed the risks found earlier. DO NOT USE FOR - diagnosing an existing defect (root-cause-analysis), page-lifecycle defects with no change proposed (webforms-lifecycle-analysis), explaining code, writing the change (implement-feature, fix-bug), line-by-line review of a diff (code-review), standalone business-rule discovery (domain-analysis).
user-invocable: false
---

# Impact Analysis

Read-only analysis of what a proposed change will touch, break or put at risk in a production legacy application, before anyone edits code. The outcome is one report: an impact register where every item has a severity, an evidence status and a precaution, plus a Go / No-Go recommendation. The same report serves the Orchestrator (before delegating), the Developer (to set boundaries) and the Code Reviewer (to verify the risks were closed).

It never edits code, never runs SQL or the application, never changes configuration, and writes no file unless the assignment names a path. Deliver the report in the response.

## When to Use

- A feature, bug fix, refactor, rename, schema or stored-procedure change, configuration change or business-rule change is about to be made and its blast radius is not yet known.
- Someone asks whether a change is safe, or what it could break.
- A finished change must be checked against a previously produced report (VERIFY mode).

## When Not to Use

| Situation | Do instead |
|---|---|
| A defect already happened and the cause is unknown | root-cause-analysis |
| No change is proposed; page misbehaves on postback | webforms-lifecycle-analysis |
| Only explain or locate how code works | Answer directly; do not produce a report |
| Asked to write or apply the change | Report impact first, then hand to implement-feature or fix-bug |
| Review a diff with no prior report | code-review (use this skill only to verify an existing report) |
| Need business rules only | domain-analysis |
| Documentation-only or comment-only change | State "no runtime impact" in one line and stop |

## Inputs

| Input | Required | Notes |
|---|---|---|
| Change description | Yes | What will change, in the requester's words. If it cannot be turned into named change points, see Step 1 |
| Mode | No | ASSESS (default, Orchestrator), BOUND (Developer), VERIFY (Code Reviewer). Step 8 |
| Prior report and final diff or files | VERIFY, BOUND | Use the report ID given in the assignment |
| Solution, projects, SQL scripts, config, tests, `docs/domain/` | Discover | Locate them yourself; never ask for paths |

## Workflow

### Step 1: Frame the change and choose the tier

1. Restate the request as change points: each symbol, file, page or control, config key, database object, public contract and business rule it will touch. Unknown parts stay listed as unknown; do not guess scope.
2. If no change point can be named, return a one-section report: scope unresolved, recommendation NO-GO, with the exact questions. Do not analyze the whole repository.
3. Choose the tier. COMPACT only when all hold: presentation, text or documentation change; no control IDs, handlers, data, configuration or contract touched; and a reference search confirmed it. Otherwise FULL. Both tiers keep all 16 report sections; COMPACT collapses empty ones to one line naming what was searched.
4. Discover the environment once: solution and projects, test projects, `docs/domain/`, database scripts, every `Web.config`. For build and markup checks recommend the commands in `.github/instructions/build-and-verify.instructions.md`; do not run them from this skill.

### Step 2: Search the blast radius

For each change point record callers, implementers, consumers and dependents, and record negative results ("searched X in Y: none"). Search recipes are in `references/dimension-checklists.md`; read it for FULL analyses. If it cannot be read, list `references/` once, continue, and state the reduced coverage.

- A clean build proves little. Markup (`.aspx`, `.ascx`, `.master`) compiles at runtime, and string keys, `FindControl`, reflection, dynamic SQL, config keys, SQL text in markup and client script are invisible to the compiler.
- "No references found" means "no static references in this repository", never "unused". Anything that could live outside the repository is UNKNOWN (Step 6).
- Follow callers up to the entry points: pages, handlers, services, jobs, reports.

### Step 3: Analyze the seven dimensions

Report only what the evidence supports. Decision rules below are the ones that are usually missed.

| Dimension | Establish | Decision rules |
|---|---|---|
| Technical | Direct and indirect files; callers; implementers and overriders; project and assembly references, binding redirects, deploy scripts; signature and contract changes; config keys and sections | No compiler error does not mean compatible. Optional parameters, changed defaults, rounding, nullability, exception types, ordering and enum numbering change behavior silently. Changing a type stored in Session or ViewState breaks sessions in flight. `machineKey`, `sessionState` and auth settings invalidate sessions, ViewState and tickets |
| Web Forms | Affected pages, masters, user controls; markup to code-behind to designer links; control ID and `ClientID` consumers (script, CSS, triggers, `FindControl`); Session, QueryString and navigation contracts | Lifecycle is delegated (Step 4). Renaming a control or user-control property compiles but fails when the page first loads, so recommend the markup check |
| Database | Tables, views, procedures, functions, triggers, indexes, jobs and reports touched; read and write sets; SQL in code, markup and config; transaction and concurrency behavior; backward compatibility | Additive and defaulted is compatible; rename, drop, retype, reorder, new required parameter, changed result shape or return codes are breaking. Dependencies outside repository scripts are UNKNOWN: recommend a DBA dependency check, never claim one. Persisted financial or quantity changes are at least HIGH |
| Business | Rules under `docs/domain/` that apply; processes; conflicts; code-only behavior | Step 5. Never invent a rule |
| Integration | External services and APIs, handlers called by script, jobs, file and mail drops, shared libraries, other applications on the same database, upstream and downstream consumers | Outside-repository consumers are UNKNOWN unless a repository file proves them. Prefer additive, versioned contracts |
| Security | Server-side authentication and authorization, input validation, output encoding, SQL construction, sensitive data in ViewState, logs and errors, session handling | Removing or weakening a server-side control, concatenated SQL, or logging credentials, tokens, session IDs or personal data is CRITICAL. Hiding a menu item or control is not authorization. Do not repeat secret values; cite file and key only |
| Regression | Existing tests that cover or will break; untested behavior; critical edge cases; priority | Find tests by symbol search. If no automated tests exist, say so and recommend characterization tests, not "run the tests". Edge cases to consider: NULL, empty, boundaries, decimal rounding, culture and time zone, concurrency, session timeout, double submit, back button, multiple tabs, large volumes |

### Step 4: Reuse the Web Forms lifecycle skill

Apply `../webforms-lifecycle-analysis/SKILL.md` (do not restate its checks) when any change point is an `.aspx`, `.ascx`, `.master`, code-behind or designer file, or the change alters something a page depends on at request time: Session or ViewState keys or types, control IDs or public properties of user controls, handler wiring, data-binding sources, dynamic controls. A shared method change that is only called from handlers triggers it only if call count, timing, exceptions or state change. When not triggered, say "page lifecycle unaffected" with the reason.

1. Read the sibling file and run its Steps 1 to 6 on the as-is files at the change points and on every file that reads or writes the same state.
2. Predict the to-be effect per phase. Mark predictions SUSPECTED unless the change is already implemented.
3. Paste its request-trace table, its WF-xx findings (keep the IDs) and its `Lifecycle analysis:` summary line into the report's Web Forms section.
4. Register each WF finding the change causes or worsens in the impact register with `Source: WF-xx`. Severities map directly (HIGH, MEDIUM, LOW); only this skill's security and data rules raise to CRITICAL.
5. If the sibling cannot be read, list `../webforms-lifecycle-analysis/` once, report reduced lifecycle coverage, and label any lifecycle claims "not per lifecycle skill".

### Step 5: Business impact through domain analysis

Apply the domain-analysis skill and `docs/ai-factory/domain-governance.md`; do not restate them. Record each applicable rule as path and heading or rule ID, status, version.

- Approved rules define expected behavior. Draft or unknown-status rules and behavior found only in code are UNVERIFIED and are never authority.
- A request that conflicts with an approved rule, or needs a material rule that is missing or unapproved, makes the affected part NO-GO until authorized clarification.
- No `docs/domain/` means business impact is "unverified: no documentation". Say so; do not fill the gap with a plausible rule.
- List ambiguities and assumptions with the question and the owner, if known.

### Step 6: Rate and label every impact

Severity is the worst credible consequence; status is how sure you are. Keep both. Do not lower severity because an impact is only suspected.

| Severity | Meaning |
|---|---|
| CRITICAL | Production outage, security vulnerability or data corruption |
| HIGH | Significant functional regression or business process disruption |
| MEDIUM | Localized functional or technical impact |
| LOW | Minor impact with limited regression risk |

| Status | Requirement |
|---|---|
| CONFIRMED | Evidence reference: file and member or line, script object, config key, or rule path and heading |
| SUSPECTED | A mechanism is visible but the link is unverified; say what would confirm it |
| UNKNOWN | Cannot be determined from the repository (external consumers, production data volume, runtime configuration, objects not in scripts); name who can answer |

Overall risk is the highest confirmed severity. An UNKNOWN that could be CRITICAL or HIGH sets overall risk to at least HIGH and needs a stated resolution.

### Step 7: Go / No-Go

| Recommendation | When |
|---|---|
| GO | No unresolved HIGH or CRITICAL; precautions are routine |
| GO WITH CONDITIONS | HIGH or MEDIUM impacts have concrete precautions and tests that become acceptance criteria |
| NO-GO | Conflict with an approved rule or a missing material rule; an UNKNOWN that could be CRITICAL or HIGH; a CRITICAL in the requested form (for example removing server-side authorization); or no identifiable change point |

NO-GO states what resolves it (decision, DBA or owner check, or a safer design) and proposes the safe alternative when the evidence supports one, such as expand-then-contract for schema changes. If the request has independent parts, give a verdict per part and let the worst set the overall one.

### Step 8: Output by role

- ASSESS (Orchestrator): the full or compact report. Section 12 includes implementation boundaries for the Developer assignment: in-scope files, out-of-scope files, contracts to preserve, ordering and rollback, required checks, and acceptance criteria each tied to IA IDs.
- BOUND (Developer): from the supplied report, confirm boundaries (allowed and forbidden files, contracts, checks). If the code shows an impact the report lacks, or a wrong status, return a "report delta"; if it raises any impact to HIGH or CRITICAL or changes the recommendation, stop and return to the Orchestrator before editing. Without a report on a non-trivial change, run a COMPACT assessment of your own change points and label it Developer-derived. After implementing, return an impact closure table: IA ID, precaution applied, evidence (diff, command, exit code), test added. Analysis itself never edits.
- VERIFY (Code Reviewer): for each IA item give Addressed, Partially addressed, Not addressed or Not applicable with evidence from files you read, separating inspected from supplied evidence. Check the change stayed inside the boundaries, and rescan the final change for new impacts using IDs IA-R01 and up. An unaddressed confirmed CRITICAL or HIGH means CHANGES_REQUIRED. Missing evidence for a precaution is a verification gap. Do not redo the whole analysis; cover the change points actually present.

### Step 9: Write the report

Use `references/report-template.md` (16 sections: executive summary; scope; direct impacts; indirect impacts; affected files and components; dependency analysis; affected business rules; database impacts; security impacts; regression risks; risk classification; recommended implementation precautions; recommended regression tests; assumptions and unresolved questions; overall risk assessment; Go / No-Go). If it cannot be read, list `references/` once and use that section order. Keep one impact register (IDs IA-01 and up) as the single source; other sections cite IDs instead of repeating. Scale length to the change: a COMPACT report fits one screen.

End with exactly one line:
`Impact analysis: <n> impacts (C/H/M/L) confirmed=<a> suspected=<b> unknown=<c>; overall=<LEVEL>; recommendation=<GO|GO WITH CONDITIONS|NO-GO>`

## Validation

- [ ] Change points are named; unknown scope is listed, not guessed.
- [ ] Every CONFIRMED impact cites a path and member or line, script object, config key or rule path and heading that you opened.
- [ ] Negative search results are recorded; "unused" is never claimed from absence alone.
- [ ] Anything that could be outside the repository is UNKNOWN with a named owner.
- [ ] Web Forms trigger decided; when applied, the sibling's trace, WF IDs and `Lifecycle analysis:` line appear unchanged and no check text was duplicated.
- [ ] Business section cites rule IDs or headings with status; no rule was invented; code-only behavior is marked unverified.
- [ ] Security items cite no secret values.
- [ ] Nothing was edited, executed or run against a database; static analysis is not execution evidence, and the report says so.
- [ ] COMPACT tier used for cosmetic changes without inflating risk; FULL tier used otherwise.
- [ ] Recommendation follows Step 7 and the final summary line is present.
- [ ] After implementation, VERIFY mode was run against the final revision.

## Common Pitfalls

| Pitfall | Solution |
|---|---|
| Treating a successful build as proof of compatibility | Use the runtime-compiled and string-keyed checks in Steps 2 and 3 |
| Reading "no references" as "unused" | Report UNKNOWN for consumers outside the repository |
| Re-explaining the page lifecycle | Delegate to the sibling skill and cite its IDs |
| Inventing the missing business rule | Report the gap, assumption and question; block affected work |
| Lowering severity because an impact is only suspected | Keep severity, change status |
| Inflating a cosmetic change | COMPACT tier; list only the real dependents such as a UI test or user guide |
| Claiming database dependencies were checked | Only repository scripts were read; recommend the DBA check |
| Producing a long report for a small change | One register, other sections cite IDs |
| Writing the report into the repository or fixing things found | Deliver in the response; the Developer implements |
| Repeating secrets or personal data found in config or logs | Cite file and key only |

## Domain integration
Classify business impact. For affected business behavior, apply domain-analysis and follow domain governance and traceability requirements. Preserve this command or skill's original scope and read-only restrictions.
