# Integrating impact-analysis into the AI Factory agents

Status: RECOMMENDATIONS ONLY. No existing agent, skill, instruction or governance file was modified, because that requires explicit approval. Each snippet below is short so the agent files stay under their 5,000-token budget. Apply them only after approval, then validate with a live run (see the end).

## How the three agents use one skill

| Agent | Mode | When | Output | Tools needed |
|---|---|---|---|---|
| Orchestrator | ASSESS | After scoping, before delegating implementation | Full or compact report; boundaries and acceptance criteria for the assignment; BLOCKED on NO-GO | read, search (already granted) |
| Developer | BOUND | Start of implementation | Boundary confirmation, report delta, then impact closure table | read, search; `edit` only for the implementation, never during analysis |
| Code Reviewer | VERIFY | Independent review of the final revision | Risk closure table, new IA-R items, verdict | read, search (already granted) |

One report ID (`IA-yyyymmdd-name`) travels through the assignment, the Developer result and the Reviewer result, so the same IDs are traced end to end.

## Suggested additions

### Orchestrator (`.github/agents/orchestrator.agent.md`)
Add under Procedure, after step 1:
> For IMPLEMENTATION requests that change existing behavior, data, configuration or shared code, run the impact-analysis skill in ASSESS mode before delegating (COMPACT tier for presentation-only changes). Copy its implementation boundaries, precautions, regression tests and report ID into the Developer assignment. If the recommendation is NO-GO, return BLOCKED with the resolution it names; do not delegate affected work. If GO WITH CONDITIONS, make each condition an acceptance criterion. Rerun it when scope changes. The Orchestrator's read-only tools are sufficient; label results as static analysis.

### Developer (`.github/agents/developer.agent.md`)
Add under Procedure, before step 3:
> When the assignment cites an impact report, run impact-analysis in BOUND mode: confirm the boundaries, stay inside them, and return a report delta before editing if the code contradicts the report. Stop and return to the Orchestrator if the delta raises an impact to HIGH or CRITICAL or changes the recommendation. After implementing, return the impact closure table with evidence.

### Code Reviewer (`.github/agents/code-reviewer.agent.md`)
Add under Review procedure, after step 1:
> When the assignment cites an impact report, run impact-analysis in VERIFY mode on the final revision: mark each impact Addressed, Partially addressed, Not addressed or Not applicable with inspected or supplied evidence; check scope boundaries; add new impacts as IA-R items. An unaddressed confirmed CRITICAL or HIGH impact is CHANGES_REQUIRED.

### Contracts (`docs/ai-factory/contracts.md`) and workflow
- Assignment: add "impact report ID, recommendation, boundaries".
- Developer result: add "impact closure table".
- Reviewer result: add "risk closure table".
- Workflow: add an `IMPACT_ASSESSMENT` state between PLANNING and IMPLEMENTING for non-trivial changes.
- Definition of done: add "no unaddressed confirmed CRITICAL or HIGH impacts from the impact report".

### Optional command
A read-only `/analyze-impact` command skill (route ANALYSIS, Orchestrator only, same pattern as `analyze-codebase`) would let users run ASSESS directly. This changes the documented eight-command set, so it also needs approval.

## Boundaries with neighboring skills (no duplication)
- implementation-planning plans the work; it may cite the impact report but should not recompute it.
- webforms-lifecycle-analysis is reused unchanged through Step 4; this skill never restates its checks.
- domain-analysis supplies business rules; this skill only records their IDs, status and relation.
- code-review inspects a diff; this skill adds risk closure against a prior report.
- root-cause-analysis explains an existing defect; a later fix still gets an impact assessment.

## Validation before relying on this integration
- Run `/implement-feature` on a disposable branch with a synthetic change that touches a shared method and a page; confirm the Orchestrator produces the report, the Developer's result includes the closure table, and the Reviewer's includes the risk closure table.
- Confirm NO-GO produces BLOCKED, and that agent files remain under 5,000 tokens.
- Confirm the Orchestrator, Developer and Reviewer can read `../webforms-lifecycle-analysis/SKILL.md` from the skill folder in the actual runtime.
