# ai-factory-v3

ai-factory-v3 is a lightweight, repository-local AI Factory for coordinating software work with GitHub Copilot in VS Code. Its core delivery workflow separates orchestration, implementation, and independent review so that changes have explicit scope, acceptance criteria, and verification evidence.

The Factory is primarily a set of Markdown agents, skills, prompts, and operating guidance—not a standalone application or an automated security boundary.

## Core delivery agents

| Agent | Role |
| --- | --- |
| [Orchestrator](.github/agents/orchestrator.agent.md) | User-facing entry point. Classifies and scopes a request, plans the work, routes it, and checks delivery evidence and quality gates. It does not implement application changes. |
| [Developer](.github/agents/developer.agent.md) | Implements the assigned, scoped change, adds or updates tests where appropriate, runs the required checks, and reports the diff and evidence. |
| [Code Reviewer](.github/agents/code-reviewer.agent.md) | Independently assesses the final change against its original criteria, reviews evidence and reports actionable findings. It does not edit or run commands. |

For implementation work, the usual flow is **Orchestrator → Developer → Code Reviewer → delivery**. Planning and analysis are read-only; a review-only request goes directly to Code Reviewer without invoking Developer. Human approval remains necessary for merge or deployment.

Quality gates are evidence-based: mandatory criteria must be met, required builds and relevant tests must pass and be reported, and the final change must receive independent review with no blocking findings. For business-sensitive work, applicable approved rules must also be traced through criteria, implementation, tests, and review. Missing required evidence is reported as a blocker rather than a pass.

The [Factory Builder](.github/agents/factory-builder.agent.md) is an optional additional agent for authoring and maintaining agents, skills, and prompts. It is not part of the core three-agent delivery loop.

## Use with VS Code GitHub Copilot

1. Open the repository in VS Code and let Copilot discover its custom agents and skills.
2. Select **Orchestrator** manually. Skills do not select or bind an agent automatically.
3. Enter one of the workflow slash commands below, followed by the request, context, constraints, and acceptance criteria.

| Command | Workflow |
| --- | --- |
| `/implement-feature` | Plan, implement, test, and independently review a scoped change. |
| `/fix-bug` | Investigate and correct a defect, then verify and review the fix. |
| `/refactor` | Make a behavior-preserving refactor and verify it. |
| `/generate-tests` | Add automated tests through the Factory workflow. |
| `/review-code` | Request an independent review of existing changes; no implementation is performed. |
| `/plan-feature` | Produce a plan without implementing it. |
| `/analyze-codebase` | Trace code and report architecture, dependencies, and risks without editing. |
| `/analyze-domain` | Discover and assess business-rule coverage without implementing changes. |

Orchestrator is the user-invocable workflow agent. Developer and Code Reviewer are delegated, non-user-invocable agents.

## Repository-local skills

The skills below are present under [`.github/skills/`](.github/skills/). They are repository-local guidance; skills supplied by a Copilot extension or other plugin are not included in this catalog.

### Workflow commands

| Skill | Purpose |
| --- | --- |
| [implement-feature](.github/skills/implement-feature/SKILL.md) | Implement a feature through Orchestrator. |
| [fix-bug](.github/skills/fix-bug/SKILL.md) | Investigate and correct a defect through Orchestrator. |
| [refactor](.github/skills/refactor/SKILL.md) | Refactor through Orchestrator while preserving behavior. |
| [generate-tests](.github/skills/generate-tests/SKILL.md) | Add automated tests through Orchestrator. |
| [review-code](.github/skills/review-code/SKILL.md) | Request an independent review through Orchestrator. |
| [plan-feature](.github/skills/plan-feature/SKILL.md) | Create a read-only implementation plan through Orchestrator. |
| [analyze-codebase](.github/skills/analyze-codebase/SKILL.md) | Analyze code and report evidence through Orchestrator. |
| [analyze-domain](.github/skills/analyze-domain/SKILL.md) | Analyze business rules through Orchestrator. |

### Specialist and supporting skills

| Skill | Purpose |
| --- | --- |
| [business-rule-extraction](.github/skills/business-rule-extraction/SKILL.md) | Extract and document rules found in application code. |
| [code-review](.github/skills/code-review/SKILL.md) | Apply the evidence-based review checklist. |
| [create-custom-agent](.github/skills/create-custom-agent/SKILL.md) | Create VS Code custom agent definitions. |
| [create-skill](.github/skills/create-skill/SKILL.md) | Scaffold repository skills. |
| [create-skill-test](.github/skills/create-skill-test/SKILL.md) | Create skill evaluation specifications and fixtures. |
| [domain-analysis](.github/skills/domain-analysis/SKILL.md) | Discover and trace domain rules for planning, implementation, testing, and review. |
| [impact-analysis](.github/skills/impact-analysis/SKILL.md) | Assess the likely impact and risks of a proposed change. |
| [implementation-planning](.github/skills/implementation-planning/SKILL.md) | Plan scoped changes, dependencies, and acceptance criteria. |
| [improve-skill-quality](.github/skills/improve-skill-quality/SKILL.md) | Diagnose and improve skill evaluation or activation results. |
| [root-cause-analysis](.github/skills/root-cause-analysis/SKILL.md) | Investigate defects and distinguish causes from symptoms. |
| [test-driven-development](.github/skills/test-driven-development/SKILL.md) | Guide focused test-first development and verification. |
| [vbnet-code-quality](.github/skills/vbnet-code-quality/SKILL.md) | Review legacy VB.NET quality while preserving behavior. |
| [webforms-lifecycle-analysis](.github/skills/webforms-lifecycle-analysis/SKILL.md) | Analyze ASP.NET Web Forms lifecycle behavior. |

## Prompts and operating guidance

The eight files in [`.github/prompts/`](.github/prompts/) are retained legacy/Local-harness prompt files corresponding to the eight workflow commands above. They are **not** the current VS Code Copilot command entry points; use the skills for the current Copilot workflow. Local harness support is deprecated. Avoid enabling duplicate command copies from both discovery mechanisms at once.

The main workflow and quality references are:

- [Workflow lifecycle and routing](docs/ai-factory/workflow.md)
- [Agent and assignment contracts](docs/ai-factory/contracts.md)
- [Definition of done](docs/ai-factory/definition-of-done.md)
- [Independent review checklist](docs/ai-factory/review-checklist.md)
- [Domain governance and traceability](docs/ai-factory/domain-governance.md)
- [Repository-wide Copilot instructions](.github/copilot-instructions.md)
- [Project instructions](.github/instructions/)

## Project layout

```text
.
├── .github/
│   ├── agents/          # Core workflow agents and optional Factory Builder
│   ├── instructions/    # Repository and technology-specific guidance
│   ├── prompts/         # Retained legacy/Local-harness prompt files
│   └── skills/          # Workflow commands and specialist/support skills
├── docs/
│   └── ai-factory/      # Workflow, contracts, quality, review, and domain governance
├── WebFormsSample.sln
├── WebFormsSample/      # Included .NET Framework 4.8 VB.NET Web Forms sample
├── AI-FACTORY-README.md # Additional setup, smoke-test, and harness notes
└── README.md
```

The included [Web Forms sample](WebFormsSample/) is secondary to the Factory documentation. It is a VB.NET ASP.NET Web Forms application targeting .NET Framework 4.8.

## Operating limitations

- Agent, skill, and instruction files are behavioral Markdown guidance, not deterministic enforcement or a security sandbox.
- Available tools, runtime aliases, and enterprise policies can differ by Copilot/runtime environment; validate them in the environment where the Factory will run.
- No model versions are pinned. The repository documentation records no live Copilot workflow execution, installed CI, or branch protection.
- A skill cannot ensure Orchestrator is selected. Select it manually before invoking a workflow command.
- For business-sensitive work, applicable and approved domain rules must be discovered and traced; do not treat existing application behavior as an authoritative business rule.
