# AI Factory v3 — Domain-aware
Three agents, prompt-driven workflows, independent review. Original instructions inspired by ECC: https://github.com/affaan-m/ECC/blob/main/agents/code-reviewer.md and https://github.com/affaan-m/ECC/blob/main/agents/planner.md (not a verbatim port).
## Install
Extract into repository root, preserving hidden .github. Merge existing instructions rather than overwriting them blindly. Open repository in VS Code and inspect Agent Customizations. Select Copilot harness and Orchestrator.
## Run
Current Copilot harness: select Orchestrator manually, then type /implement-feature followed by task details. Other commands: /fix-bug, /refactor, /review-code, /analyze-codebase, /generate-tests, /plan-feature, /analyze-domain. The eight command skills provide these workflows. Skills do not enforce agent selection; the body asks users to switch when needed.
Legacy Local harness: .github/prompts contains equivalent prompt files with agent: Orchestrator. The agents target Copilot; if using Local, change target to vscode in all three agents and validate tool names. Local is deprecated; do not rely on legacy support long term. Do not activate duplicate command copies where both discovery mechanisms coexist.
## Smoke test
1. Confirm three agents discovered; only Orchestrator user-facing. Verify tool inventory and actual restrictions; aliases may differ by runtime.
2. Select Orchestrator, run /plan-feature for a harmless change; verify no edits.
3. Run /implement-feature in a disposable branch with synthetic data; inspect actual Developer and Reviewer tool calls and final diff.
4. Run /review-code; confirm Developer is not invoked and no files change.
5. Test missing build tool or required subagent: must report BLOCKED.
## Limitations
Markdown is behavioral guidance, not a deterministic engine or security sandbox. Copilot does not load legacy prompt files in the current harness; skills cannot bind an agent automatically. Tool aliases and enterprise policies need runtime validation. No models pinned; three correction cycles chosen as default. No CI or branch protection installed. No source code or customer information included.
## References
- https://code.visualstudio.com/docs/agent-customization/migrate-customizations
- https://code.visualstudio.com/docs/agents/reference/custom-agent-file-reference
- https://code.visualstudio.com/docs/agents/reference/agent-skills-reference
- https://code.visualstudio.com/docs/agent-customization/prompt-files

## Existing domain documentation
Your existing docs/domain folder is deliberately not included or overwritten. Keep it in place. Optional index and rule templates are under docs/ai-factory/templates. Merge or copy only if useful. The agents can discover existing documents even without an index or rule IDs; unknown approval status remains unverified.
## Domain smoke tests
- Run /analyze-domain for an existing capability; verify actual independent Reviewer invocation, cited rule paths and no edits.
- Run /plan-feature for a domain-sensitive change; verify rule-derived criteria and conflict escalation.
- In a disposable branch, implement a synthetic rule change and verify traceability across code, tests and review. A missing mandatory rule or conflicting approved rule must block affected implementation.
No live Copilot execution has been performed.
