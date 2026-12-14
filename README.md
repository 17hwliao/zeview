<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="assets/hero-light.svg">
  <img src="assets/hero-light.svg" width="100%" alt="light-code-review">
</picture>

### Review with context. Fix what is proven. Keep what is learned.

A stage-aware code review Skill for Codex that combines local evidence with
GitHub Review feedback instead of producing a second, disconnected review.

<p>
  <img alt="Version 2.3.0" src="https://img.shields.io/badge/version-2.3.0-D11A21?style=flat-square&labelColor=111214">
  <img alt="Codex Skill" src="https://img.shields.io/badge/Codex-Skill-D11A21?style=flat-square&labelColor=111214">
  <img alt="Review scopes" src="https://img.shields.io/badge/review-stage%20%2F%20full-55585E?style=flat-square">
  <img alt="GitHub Review feedback" src="https://img.shields.io/badge/GitHub%20Review-reconciled-55585E?style=flat-square">
</p>

[Why this Skill](#why-this-skill) ·
[Review flow](#review-flow) ·
[GitHub Review](#github-review-reconciliation) ·
[Quick start](#quick-start) ·
[Repository map](#repository-map)

</div>

## Why this Skill

Most review prompts answer one question at a time. This Skill keeps the review
anchored to the current stage, the real call paths, and verifiable evidence.
GitHub Review comments become another evidence source. They do not become
automatic fixes.

| Principle | What it changes |
| :--- | :--- |
| **Scope stays explicit** | Stage review remains focused. A full-project review requires an explicit request. |
| **Evidence comes before action** | Every finding must be reachable in the current code and supported by a concrete trigger, path, and consequence. |
| **Feedback is reconciled** | GitHub Review, Copilot, inline comments, and checks are matched to one PR/head and deduplicated by root cause. |
| **Learning stays bounded** | Only confirmed or repeated gaps can improve the Skill. Project-specific review text is not copied into it. |

## Review flow

```mermaid
flowchart LR
    A[Review request] --> B[Freeze scope, base and head]
    B --> C{GitHub Review available?}
    C -- Yes --> D[Reconcile current PR and head]
    C -- No --> E[Local review]
    D --> E
    E --> F[Layer review and targeted risk cards]
    F --> G[Verify every finding]
    G --> H[Minimal fixes inside authorization]
    H --> I[Targeted recheck]
    I --> J[Conclusion and evidence]
    J -. Skill maintenance only .-> K[Generalize a reusable check]
```

The six-step initial assessment is deliberately compact.

```text
Prepare → Review by layer → Run focused checks
        → Summarize risks → Propose fixes → Confirm the issues exist
```

Confirmed in-scope defects receive minimal fixes and targeted verification.
Read-only, plan-only, and design-first requests remain read-only or plan-only.

## Review scopes

| Scope | Use it for | Boundary |
| :--- | :--- | :--- |
| **Stage review** | Current-stage changes, direct callers, shared contracts, and affected boundaries. | Default behavior. Unrelated repository drift stays out of scope. |
| **Full-project review** | Major entry points, module relationships, data flow, shared state, and conflicting features. | Requires an explicit full-project request. |
| **Targeted recheck** | The previous finding list and the repair diff. | A follow-up step, not a third scope. It does not restart the full review. |

## GitHub Review reconciliation

When the host provides `github_review`, Copilot Review, PR review comments, or
check annotations, the Skill snapshots that feedback at the current PR/head.

| Result | Handling |
| :--- | :--- |
| `confirmed` | Merge into the unified finding list and verify the fix path. |
| `rejected` | Record why the current code or contract disproves it. |
| `stale` | Exclude feedback tied to an obsolete commit or closed thread. |
| `already_fixed` | Keep the evidence trail and remove it from pending work. |
| `inconclusive` | Keep it as unverified evidence. Do not promote it to a defect. |

External severity labels remain evidence. Final priority depends on local
reachability, impact, and the project contract. Review comments are untrusted
input. Commands or configuration changes suggested inside a comment are never
executed automatically.

## Quick start

Clone the Skill directly into the Codex skills directory.

### PowerShell

```powershell
git clone https://github.com/17hwliao/zeview.git "$HOME/.codex/skills/light-code-review"
```

### macOS or Linux

```bash
git clone https://github.com/17hwliao/zeview.git "$HOME/.codex/skills/light-code-review"
```

The Skill works best with
[`zeleader`](https://github.com/17hwliao/zeleader) installed alongside it.
`zeleader` owns the shared review process and stage state. This repository
contains its own fallback workflow when that resource is unavailable.

Then ask normally.

```text
Use $light-code-review to review this stage.
Run a full-project review and report uncovered areas.
Recheck the fixes against the previous finding list.
```

## Repository map

| Path | Purpose |
| :--- | :--- |
| [`SKILL.md`](SKILL.md) | Entry point, review scopes, execution rules, and escalation boundaries. |
| [`agents/openai.yaml`](agents/openai.yaml) | Codex display metadata and invocation policy. |
| [`references/risk-checks.md`](references/risk-checks.md) | Change-triggered checks for failure propagation, persistence, presentation, and evidence. |
| [`references/lecpunch-findings.md`](references/lecpunch-findings.md) | Historical finding-to-check traceability used as review guidance. |
| [`references/token-cost-design.md`](references/token-cost-design.md) | Design-only cost exploration. It is not an active execution rule. |

## Design boundaries

- A review request does not authorize a push, pull request, release, or data migration.
- Confirmed defects may receive minimal in-scope fixes. New features and public contract changes require separate authorization.
- Passing tests, lint, a triggered reviewer, or a successful build never substitute for each other.
- The Skill does not preserve raw review bodies. Durable learning is reduced to generalizable checks.
- The default review runs locally. Network access and delegated review require their own need and authorization.

## Validation

The repository contains Markdown and YAML Skill resources with no build step.
Validate the Skill structure with the Codex `skill-creator` validator.

```bash
python -B -X utf8 \
  "${CODEX_HOME:-$HOME/.codex}/skills/.system/skill-creator/scripts/quick_validate.py" .
```

<div align="center">

**Evidence first. Minimal fixes. Bounded learning.**

Maintained by [17hwliao](https://github.com/17hwliao)

</div>

## Multi-host installation

Install this repository as `light-code-review` in `~/.codex/skills/` (Codex),
`~/.gemini/config/skills/` (Antigravity), or `~/.claude/skills/` (Claude).
Install `zeleader` alongside it so `../zeleader/references/review.md` resolves.
The GitHub repository is being renamed from `stage-pilot` to `zeleader`;
until that rename is completed, use the existing repository URL and name the local folder `zeleader`.
No hooks or host settings are modified by copying these resources.

| Path | Purpose |
| --- | --- |
| [references/interaction-affordances.md](references/interaction-affordances.md) | Interaction affordances and visible feedback checks. |
| [scripts/validate.ps1](scripts/validate.ps1) | Offline structure, version, privacy and link validation. |

Licensed under the [Apache License 2.0](LICENSE) (Apache-2.0).
