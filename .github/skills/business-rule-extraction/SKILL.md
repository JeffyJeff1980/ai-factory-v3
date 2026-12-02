---
name: business-rule-extraction
description: Extract, consolidate, and document source-derived business rules from legacy VB.NET, C#, ASP.NET Web Forms, .NET Framework 4.8, and SQL Server applications in docs/domain. USE FOR requests to find implicit rules in application code, trace them across layers, or create/update business-rule documentation. DO NOT USE for analyzing compliance with existing domain rules without generating documentation (domain-analysis), assessing a proposed change's blast radius (impact-analysis), diagnosing Web Forms lifecycle defects (webforms-lifecycle-analysis), or general VB.NET quality reviews (vbnet-code-quality).
---
# Business Rule Extraction
Trace implicit business behavior through legacy application layers and turn it into structured, evidence-backed documentation under `docs/domain/`. Treat code as evidence of implemented behavior, not proof of approved business intent. Application analysis is read-only; only create or update domain documentation when the request authorizes documentation generation.

## When to Use
- A user asks to extract, consolidate, document, or update business rules found in a legacy enterprise application.
- Business behavior is spread across Web Forms pages, services, data access, SQL objects, configuration, tests, or external contracts.
- Existing domain documentation needs source traceability, conflict identification, or incremental updates.

## When Not to Use
| Situation | Use instead |
|---|---|
| Compare existing approved domain rules with code for planning, implementation, testing, or review, without creating source-derived documentation | `../domain-analysis/SKILL.md` |
| Assess the blast radius of a proposed application or business-rule change | `../impact-analysis/SKILL.md` |
| Diagnose a defect caused by Web Forms request lifecycle, ViewState, or event wiring | `../webforms-lifecycle-analysis/SKILL.md` |
| Review or modernize VB.NET language usage without extracting business documentation | `../vbnet-code-quality/SKILL.md` |

Use the related skills only for their relevant concerns; do not reproduce their full checklists or create circular skill dependencies.

## Inputs
| Input | Required | Description |
|---|---|---|
| Functional scope | Yes | Capability, process, operation, or behavior to investigate; if unspecified, discover a narrow scope from the request and confirm before an exhaustive repository-wide extraction |
| Documentation generation authorization | Yes | The request must clearly ask to create or update business-rule documentation before changing `docs/domain/` |
| Application sources and existing documentation | Discover | Locate source, SQL, config, tests, contracts, and `docs/domain/` yourself; do not ask for paths that repository search can discover |
| Stakeholder-confirmed requirements | No | Use only when explicit validation evidence and its provenance are available |

## Workflow
### Step 1: Bound the extraction
1. State the requested capability, applications, known exclusions, and whether documentation generation is authorized.
2. Keep the extraction proportionate. Do not turn a focused request into an application-wide catalog.
3. If the behavior or scope cannot be determined without a materially different interpretation, ask for clarification before documenting affected rules. Continue unrelated technical discovery where possible.

### Step 2: Inspect existing domain knowledge
1. Read `docs/domain/README.md` if it exists. If it does not, search `docs/domain/` recursively for relevant documents; if the directory is absent, record that fact.
2. Follow relevant indexes, glossary entries, capability documents, rule references, versions, statuses, and approval history. Treat drafts, unknown statuses, and inferred statements as unverified.
3. Read `docs/ai-factory/domain-governance.md` and apply `../domain-analysis/SKILL.md` for authority, applicability, and traceability. Do not overwrite or downgrade confirmed business requirements.
4. Search for equivalent rules before creating any new rule. Preserve existing identifiers and local naming conventions.

### Step 3: Inventory sources and map execution paths
1. Discover the solution, projects, applicable instructions, and relevant source files. Inspect only files needed for the requested functional scope.
2. Find entry points and business operations, then trace execution across page/control markup, code-behind, handlers, validators, services, domain classes, repositories/data access, and database objects. Follow callers and callees far enough to understand conditions and outcomes; do not treat each file as an isolated rule source.
3. Inspect relevant SQL queries, stored procedures, functions, triggers, configuration keys, constants, enumerations, unit tests, functional/technical documentation, and external service contracts.
4. Use tests and documentation as corroborating evidence, recording their provenance and authority. A passing test demonstrates implementation behavior, not stakeholder approval.
5. Record unreadable, missing, generated, external, or inaccessible sources as coverage limitations. Do not infer absence from a search that did not cover the relevant location.

### Step 4: Extract candidate rules
For each candidate, identify the triggering context, predicates, inputs, resulting behavior, state changes, boundaries, and exceptions. Classify it as one or more of:

- Eligibility: qualification, prerequisites, acceptance/rejection, restrictions, exclusions.
- Calculation: formulas, rates, fees, penalties, precision, rounding, thresholds.
- Validation: mandatory or accepted values, cross-field conditions, date/amount limits.
- Workflow: sequences, state transitions, approvals, navigation, termination.
- Authorization: business permissions, role restrictions, approval authority, contextual access.
- Temporal: effective/expiry dates, deadlines, business-day and time-dependent conditions.
- Exception: overrides, special cases, fallbacks, alternate processing.

Separate business decisions from technical behavior. For example, a Web Forms lifecycle condition is not itself a business rule unless it demonstrably changes a business outcome; consult `../webforms-lifecycle-analysis/SKILL.md` for lifecycle interpretation. Consult `../vbnet-code-quality/SKILL.md` when VB.NET conversion, comparison, evaluation, or exception semantics affect the observed condition. Apply `../impact-analysis/SKILL.md` only when an actual change-impact assessment is also in scope.

### Step 5: Establish evidence and status
1. Support every rule with source evidence: application/project, relative file path, class/module, method/procedure, line numbers when available, and related database objects or configuration keys. Include a short code excerpt only when needed to make the evidence clear; never copy secrets or customer data.
2. Distinguish observed behavior from documented expectations. Use exactly one verification status per documented rule:
   - `EXTRACTED`: directly supported by application source code.
   - `INFERRED`: inferred from multiple implementation details, without direct support for the complete rule.
   - `DOCUMENTED`: supported by existing functional documentation.
   - `CONFIRMED`: explicitly validated by an authorized business stakeholder, with validation evidence and provenance.
   - `CONFLICTING`: applicable sources materially contradict one another; describe each behavior separately and preserve each source.
   - `UNVERIFIED`: evidence is insufficient to establish the rule.
3. Never assign `CONFIRMED` based only on code, tests, technical documentation, or an undocumented assertion. Do not label implementation behavior legally or contractually correct.
4. For financial behavior, trace decimal types, scale, operation order, rounding mode, effective dates, boundaries, configuration/data dependencies, and transaction states when present. Record unknowns; do not certify legal or contractual correctness.

### Step 6: Reconcile duplicates and conflicts
Compare candidate rules with existing rule IDs and across applications, execution paths, configurations, and database objects. Consolidate only equivalent behavior. If conditions, outcomes, boundaries, or effective dates differ, document the distinct paths and set the status to `CONFLICTING` where the source conflict is unresolved. Do not silently choose an authority, infer intentional variation, discard a potentially obsolete source, or overwrite confirmed requirements with code behavior. Record dependencies between rules and identify unresolved duplication or possible obsolescence.

### Step 7: Document incrementally
1. When generation is authorized, write only business documentation under `docs/domain/`. Never change application source, tests, databases, configuration, or existing agent/skill definitions.
2. Preserve established directory, file, status, and identifier conventions. If no documentation structure exists, organize only the requested capability; do not create empty files or speculative directories.
3. Preserve existing IDs. For new rules, use the repository's established ID scheme; if none exists, choose a stable capability-based ID such as `BR-CAPABILITY-001`, check uniqueness first, and never renumber it later.
4. Use `references/business-rule-template.md` for new rules, adapting it to existing conventions. Use a decision table when prose obscures conditional branches. Add or update an index only when one already exists or is needed to make the requested documentation discoverable.
5. Preserve manually validated content and approval history. Do not change domain documents without explicit authorization, or resolve authority conflicts by editing the documentation to match code.

### Step 8: Validate and report
1. Check every new or updated rule for classification, status, unique/preserved ID, evidence traceability, related rules, open questions, and consistency with the sources read.
2. Verify relative source paths and line numbers when available. If lines cannot be established, say so instead of inventing them.
3. Confirm only authorized `docs/domain/` files changed. Report source files inspected by path and component; do not claim exhaustive coverage when sources were unavailable.
4. Provide a concise extraction report with:
   - Functional scope analyzed.
   - Source files and components inspected.
   - Number of new rules identified and existing rules updated.
   - Conflicting or duplicated rules.
   - Undocumented dependencies.
   - Rules requiring stakeholder validation.
   - Documentation files created or modified.
   - Extraction limitations and unresolved questions.
5. State when no rules were established. Report an empty documentation set truthfully; never create placeholder rules or claim a successful extraction when evidence was insufficient.

## Validation
- [ ] Scope and documentation authorization are explicit.
- [ ] Existing domain documentation and governance were checked before writing.
- [ ] Rules are traced across relevant layers and each has supporting evidence.
- [ ] Implementation behavior is distinct from documented or stakeholder-confirmed expectations.
- [ ] Each rule has one permitted verification status and an applicable classification.
- [ ] Duplicates, conflicts, financial uncertainties, dependencies, and missing evidence are visible.
- [ ] Only authorized domain documentation changed; no source, database, or configuration was modified.
- [ ] The output report covers all nine required items and does not overstate completeness.

## Common Pitfalls
| Pitfall | Solution |
|---|---|
| Treating code as proof of business intent | Label source-observed behavior `EXTRACTED` or `INFERRED`; require explicit stakeholder evidence for `CONFIRMED` |
| Reading only a page or method | Trace callers, callees, services, data access, SQL objects, configuration, tests, and contracts relevant to the outcome |
| Confusing lifecycle mechanics with policy | Use the Web Forms lifecycle skill only to explain execution order; document a rule only when business behavior is evidenced |
| Consolidating different applications or paths | Preserve each condition and outcome; record unresolved differences as `CONFLICTING` |
| Replacing established IDs or validated content | Search first, preserve IDs and approval history, and make additive evidence updates |
| Assuming a financial formula is correct | Record exact arithmetic and uncertainty; do not imply legal or contractual validation |
| Creating a broad knowledge base from a narrow request | Document incrementally within the authorized capability and report uninspected sources |
| Silently omitting inaccessible evidence | State the missing source, impact on confidence, and follow-up question or validation needed |
