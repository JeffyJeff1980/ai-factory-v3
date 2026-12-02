# Workflow
Implementation: ANALYZING → PLANNING → IMPLEMENTING → TESTING → REVIEWING → APPROVED → COMPLETED. CHANGES_REQUIRED returns to Developer; maximum three correction cycles after initial review. BLOCKED ends execution with evidence and next action.
Review: SCOPE → REVIEWING → REPORT. Analysis/planning: DISCOVER → REPORT. No edits for read-only routes.
Use the same accessible workspace or an explicit diff snapshot. Orchestrator checks that review covers the final changed revision. Never equate agent text with verified tool execution. Human approval remains required for merge/deploy.

## Domain-aware routes
All routes begin with business-impact classification. Business-sensitive implementation: DISCOVER_DOMAIN → PLAN → IMPLEMENT → TEST → INDEPENDENT_REVIEW → TRACEABILITY_GATE → DELIVER. Recheck affected rules during corrections. Material ambiguity blocks affected implementation.
DOMAIN_ANALYSIS: DISCOVER_DOMAIN → MAP_CODE_AND_TESTS → INDEPENDENT_COMPLIANCE_REVIEW → REPORT. No Developer or edits; report gaps without implying approval.
