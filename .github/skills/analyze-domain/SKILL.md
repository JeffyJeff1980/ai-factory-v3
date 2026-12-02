---
name: analyze-domain
description: Analyze business rules through the AI Factory Orchestrator.
disable-model-invocation: true
---
Run only with Orchestrator selected. Otherwise ask the user to select Orchestrator and rerun.
# Analyze business domain
Use the accompanying user request as input. Route: **DOMAIN_ANALYSIS**.
Apply domain-analysis, identify applicable rules and authority, trace implementation and tests, and invoke Code Reviewer independently to assess compliance. Report discrepancies, undocumented behavior, coverage, evidence, business risks and questions for the business owner. Include the traceability matrix from docs/ai-factory/domain-governance.md.
Read-only: do not invoke Developer, edit source or alter domain documentation. Missing rules may be reported without blocking delivery of the analysis report. Never imply code approval.
