# Agent communication contracts
Use Markdown sections (logical contracts, not runtime-validated schemas). Never include secrets.
## Assignment
Task ID; route; objective; scope and non-goals; acceptance criteria with IDs; constraints; baseline/revision; required verification; prior findings; expected result.
## Developer result
Task ID; status READY_FOR_REVIEW or BLOCKED; changed files and revision/diff scope; summary; decisions; criteria mapping; commands and exit status, test counts if known, skipped checks; pre-existing failures; finding IDs and resolutions; limitations.
## Reviewer result
Task ID; reviewed revision/diff scope; criteria assessment; findings (ID, severity, confidence heuristic, file/line, trigger, expected/actual, evidence, impact, remediation, blocking flag); verification gaps; verdict APPROVED, CHANGES_REQUIRED or BLOCKED.
## Orchestrator result
Task ID; objective; route; summary; criteria results; changed files; verification; verdict or not applicable; correction count; risks; status COMPLETED or BLOCKED.
Track finding IDs across rounds. If the diff changes after approval, review again.

## Domain extension (all contracts)
Assignment: business impact classification and rationale, source paths/headings, rule IDs, status/version, constraints, acceptance criteria, exceptions, scenarios, conflicts and unknowns.
Developer result: rule-to-criteria-to-code-to-test mapping, actual evidence, discrepancies and newly identified rules.
Reviewer result: independently consulted sources, rule-level compliance, findings tied to rules and verification gaps; verdict on final revision.
Orchestrator result: consolidated traceability matrix, domain authority and gaps, escalation decisions and final status. For DOMAIN_ANALYSIS report coverage and findings, not implementation approval. Use docs/ai-factory/domain-governance.md.
