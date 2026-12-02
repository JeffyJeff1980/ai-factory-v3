# Domain governance and traceability
## Discovery and authority
Security and governance constrain every task. Approved applicable domain rules establish expected business behavior; authorized task requirements define scope and proposed changes. Architecture and engineering instructions constrain implementation. Existing code describes current behavior. Conflicts between authorized requirements and approved rules require clarification rather than automatic precedence. Draft or unknown-status rules are not authoritative. Record provenance and applicability. If the index is absent, search docs/domain directly.
## Traceability matrix
For each applicable rule, maintain one or more rows:
| Rule ID or path/heading | Source/version/status | Acceptance criterion | Code location | Test scenario and evidence | Review status |
|---|---|---|---|---|---|
| Example reference only | Unverified | AC-01 | Pending | Not run | UNVERIFIED |
Statuses: VERIFIED, FAILED, UNVERIFIED, NOT_APPLICABLE (with rationale). Only actual evidence supports VERIFIED. Use file/line or symbol references when available. The reviewer independently assesses final revision. A mandatory failed or unverified rule blocks implementation completion.
## Escalation
Report conflicting sources and affected behavior, missing decisions, proposed questions and the responsible business owner if known. Do not fabricate decisions. Read-only reports may finish with unresolved questions. Unrelated technical work can continue if demonstrably unaffected.
## Change control
Preserve existing domain documentation. Explicit authorization is required for edits; include rule changes and their downstream impact in scope and independent review. No real business rules are supplied by this archive.
