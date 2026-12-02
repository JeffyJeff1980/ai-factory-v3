---
name: vbnet-code-quality
description: 'Analyze, review, and incrementally improve legacy VB.NET applications targeting .NET Framework 4.8 while preserving behavior and business rules. USE FOR: Option Strict or Option Explicit issues, narrowing conversions, late binding, Nothing handling, AndAlso versus And, IIf, exception swallowing, resource leaks, maintainability reviews, and safe VB.NET modernization. DO NOT USE FOR: Web Forms page-lifecycle analysis (webforms-lifecycle-analysis), pre-change blast-radius assessment of behavior or shared-dependency refactors (impact-analysis), standalone business-rule discovery (domain-analysis), or dedicated vulnerability reviews (security-review).'
---

# VB.NET Code Quality

Analyze, review, and, only when requested, improve legacy VB.NET code with evidence-based recommendations that preserve existing behavior, public contracts, and approved business rules. Treat the project's actual compiler, target framework, configuration, and call sites as constraints; do not assume that a recommendation is compatible merely because it is valid in a newer VB.NET or .NET release.

## When to Use

- Reviewing VB.NET code for type safety, language-specific behavior, exception handling, resource management, or maintainability.
- Diagnosing a specific VB.NET runtime or correctness concern when its cause is within these areas.
- Planning or implementing a small, incremental VB.NET modernization after compatibility and behavior risks are understood.

## When Not to Use

| Situation | Use instead |
|---|---|
| A defect depends on ASP.NET Web Forms lifecycle, postback, ViewState, dynamic controls, event wiring, or request-time binding | Read and apply `../webforms-lifecycle-analysis/SKILL.md`; preserve its scope and findings |
| A proposed refactor may change observable behavior or affect shared dependencies, public contracts, or consumers | Read and apply `../impact-analysis/SKILL.md` before recommending or making the change |
| Business rules need to be discovered or adjudicated | Apply the repository's `domain-analysis` skill and domain-governance workflow |
| The request is a dedicated vulnerability assessment | Use the designated security-review workflow; report security concerns encountered here only as an escalation |
| The request asks only for an explanation or location of code | Answer directly without producing a full code-quality review |

## Inputs

| Input | Required | Description |
|---|---|---|
| Code or concern to analyze | No | If not supplied, discover the relevant project and scope narrowly from the request |
| Requested outcome | No | Review, diagnosis, recommendations, or an explicitly authorized code change |
| Project files and relevant callers | Discover | Inspect the VB project, configuration, source, tests, and call sites needed to substantiate findings |
| Applicable domain rules | Discover when business behavior may be affected | Follow `docs/domain/README.md` and the domain-governance instructions when present |

## Workflow

### Step 1: Establish scope and compatibility

1. Locate the solution and relevant `.vbproj`, `.vb`, configuration, and test files. Confirm `TargetFrameworkVersion`; do not infer it from the age of the code or a prebuilt assembly.
2. Inspect project compiler settings and file-level `Option Strict`, `Option Explicit`, `Option Infer`, and `Option Compare` statements. Record differences; do not assume project defaults apply uniformly.
3. Determine what compiler/toolchain the project actually supports before suggesting syntax or APIs. A .NET Framework 4.8 target does not by itself prove a particular compiler version. Do not introduce APIs unavailable to .NET Framework 4.8 or language features unsupported by the project's compiler.
4. Follow relevant callers, overrides, event handlers, shared state, and public interfaces far enough to understand the behavior at issue. Treat unreadable or external consumers as unknown, not absent.
5. Keep analysis read-only unless the user explicitly requests implementation. Do not expand a narrow request into a repository-wide cleanup.

### Step 2: Classify business impact

For every task, state whether business behavior may be affected and why. If not, explain briefly why domain discovery is not applicable.

When behavior could change, read applicable domain documentation, starting with `docs/domain/README.md` if present, and follow `docs/ai-factory/domain-governance.md`. Apply `domain-analysis` as appropriate. Approved applicable rules are authoritative; code behavior alone does not establish a business rule. Cite rules by ID or stable path and heading, including status/version where available. If a material rule is missing, ambiguous, contradictory, or unapproved, do not invent one: block the affected recommendation or implementation and identify the clarification needed. Do not modify domain documents without explicit authorization.

### Step 3: Analyze VB.NET behavior, not just syntax

Use the following checks where relevant. Report a construct as an issue only after checking its surrounding code, types, settings, callers, and execution path.

| Area | Inspect and decide |
|---|---|
| Type safety | Identify implicit and narrowing conversions, `Object` use, late binding, and the effective `Option Strict`, `Option Explicit`, and `Option Infer` settings. Check the source and destination types and runtime value range before calling a conversion unsafe. Distinguish reference casts (`DirectCast`, `TryCast`) from conversion semantics (`CType`); recommend only the form that matches the actual type relationship and nullability. Check `Nothing` before dereference or unboxing where it can occur; handle nullable value types explicitly. |
| Evaluation and operators | Check whether `And`/`Or` evaluate both operands where a condition relies on short-circuiting; verify that replacing them with `AndAlso`/`OrElse` preserves required side effects. `IIf` evaluates both branches; recommend the `If` operator only when its types and compiler compatibility are suitable. Distinguish reference identity with `Is` from value equality and inspect overloaded/effective comparison semantics before changing it. |
| Parameters and arrays | Check `ByRef` for caller-visible mutation or aliasing before suggesting `ByVal`; inspect optional parameter defaults and callers before changing signatures or defaults. Verify `ReDim`/`ReDim Preserve` bounds and retained dimensions. Look for accidental default-property access that hides the member actually being read or written. |
| String behavior | Determine the scope and effect of `Option Compare` and any explicit comparison mode. Do not replace comparisons without checking case sensitivity, culture/binary behavior, and the expected data. |
| Exceptions | Trace `Try`/`Catch`/`Finally` behavior and identify legacy `On Error Resume Next`, empty handlers, or caught exceptions that hide failure or leave state inconsistent. `Throw ex` resets the stack trace; recommend `Throw` when rethrowing the current exception. Do not remove or narrow handling until callers and cleanup/rollback behavior are understood. |
| Resources and state | Check ownership and disposal of `IDisposable` objects, database connections/commands/readers, streams, and files. Recommend `Using` only when the scope owns the resource and disposal timing is correct. Check event subscription cleanup, and distinguish instance-level state from `Shared` state for lifetime, concurrency, and test isolation. |
| Maintainability | Identify concrete risks from long or deeply nested methods, duplication, unnecessary mutable state, magic values, unclear names, excessive coupling, or overuse of `Module`/`Shared`. Explain how the pattern impedes correctness or safe change; do not treat personal style preferences as defects. |
| Incremental modernization | Prefer the smallest compatible change. Preserve public signatures, default values, side effects, exception behavior, ordering, and data semantics unless change is explicitly intended. Check project references and framework/compiler compatibility; avoid broad rewrites and APIs from newer .NET versions. |

### Step 4: Apply the skill-composition gates

- **Potential behavior or shared-dependency change:** Before proposing or implementing a refactor that could affect observable behavior, shared code/state, public contracts, or external consumers, read and apply `../impact-analysis/SKILL.md`. Follow its evidence, domain, and Go/No-Go requirements; do not reproduce its full impact register here. If no such change is proposed, state why the impact-analysis gate is not triggered.
- **Web Forms lifecycle:** When analysis involves `.aspx`, `.ascx`, `.master`, page code-behind/designer files, or relevant request lifecycle/state/binding behavior, read and apply `../webforms-lifecycle-analysis/SKILL.md`. Do not duplicate its lifecycle checks. Include or reference its request trace and findings as that skill directs. If the code-quality issue is unrelated to lifecycle behavior, state the reason lifecycle analysis is not applicable.
- If a referenced skill cannot be read, report the limitation and the reduced coverage. Do not silently substitute a partial analysis for the required skill.

### Step 5: Validate each candidate finding

1. Re-read enough surrounding code to verify the condition, execution path, effective types/options, and any relevant guards or cleanup.
2. Cite an exact file path and line number (or the narrowest applicable line range) and include a concise, faithful code excerpt. Do not report a guess as a confirmed defect.
3. Separate **functional defects** from **maintainability improvements** and **stylistic preferences**. Do not elevate style preferences into defects; normally omit them unless requested.
4. Explain a runtime consequence only when the evidence supports it. If impact depends on external configuration, input, concurrency, or an unverified caller, label it as uncertain and state what would confirm it.
5. For a proposed correction, check semantic changes such as conversion/rounding, null behavior, evaluation order, string comparison, exceptions, resource ownership, event timing, and public API compatibility.
6. If implementation was explicitly requested, make only the scoped changes, add or update focused tests when feasible, and run the project's documented build/test checks that cover them. Report actual commands and outcomes; distinguish unrun checks from passing checks. For analysis-only requests, do not imply that code was compiled or executed.

### Step 6: Report findings

Scale the report to the request. For every finding, include:

- **Severity:** `CRITICAL`, `HIGH`, `MEDIUM`, or `LOW`.
- **Category:** functional defect, maintainability improvement, or stylistic preference.
- **Location:** file path and line number, with a relevant code excerpt.
- **Problem:** what the code does and why it is problematic.
- **Potential runtime consequences:** concrete effects supported by evidence; say when they are conditional or unverified.
- **Recommended correction:** a compatible, behavior-preserving fix or an explicit statement that a business/compatibility decision is needed.
- **Regression risk:** what behavior, callers, data, or contracts could change and what should be checked.

Use this severity guide:

| Severity | Guidance |
|---|---|
| CRITICAL | Strong evidence of a severe production failure, data corruption/loss, or comparably severe consequence |
| HIGH | A likely significant functional failure, hidden exception/failure, or broad regression on a normal path |
| MEDIUM | A bounded but meaningful functional risk or correctness fragility |
| LOW | Limited-risk maintainability concern with a concrete effect; not a preference-only style note |

Do not inflate severity based on hypothetical consequences. Where useful, add a confidence/evidence label such as confirmed, conditional, or unverified, independently of severity. Provide concrete before-and-after VB.NET examples when they clarify the issue, and ensure the example matches the project's compiler and framework constraints. End with a concise scope/verification note stating any important assumptions, gaps, or checks not run.

## Validation

- [ ] Project target framework, relevant compiler settings, and file-level `Option` statements were verified rather than assumed.
- [ ] Each reported issue is evidenced by opened code at the cited location and checked against surrounding control flow and callers.
- [ ] Runtime consequences, severity, and certainty are not stronger than the evidence.
- [ ] Functional defects, maintainability improvements, and style preferences are distinguished.
- [ ] Recommendations preserve documented business rules, public contracts, and .NET Framework 4.8/compiler compatibility.
- [ ] The impact-analysis and Web Forms lifecycle gates were applied when triggered, or their non-applicability was explained.
- [ ] Any requested implementation was validated with actual project checks; skipped or unavailable checks are reported truthfully.
- [ ] No application code was changed unless the user explicitly requested it.

## Common Pitfalls

| Pitfall | Solution |
|---|---|
| Assuming all project files share the same `Option` settings | Inspect project-level settings and each relevant file's declarations |
| Replacing every `And`/`Or` with short-circuit operators | Check side effects and required evaluation of both operands first |
| Replacing `IIf` mechanically | Check branch side effects, result types, and compiler support for the `If` operator |
| Treating `Is` and `=` as interchangeable | Verify reference identity, value equality, overloads, and effective comparison semantics |
| Changing `ByRef`, an optional default, or a public signature as cleanup | Trace callers and compatibility; use impact-analysis when behavior/contracts/shared dependencies may change |
| Wrapping every object in `Using` | Establish ownership and disposal timing; do not dispose caller-owned or shared resources |
| Modernizing to syntax or APIs from a newer runtime | Verify compiler and .NET Framework 4.8 availability before recommending or using them |
| Inferring business intent from current code | Consult approved domain rules; report missing authority and block only the affected decision |
| Reporting an apparent issue without checking guards or execution paths | Re-read the surrounding code and label unresolved dependencies as conditional or unknown |
