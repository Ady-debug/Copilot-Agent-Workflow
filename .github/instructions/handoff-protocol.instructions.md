---
description: "Use when handing off work to the next stage, transitioning between agents, checking workflow status, or returning work to a previous stage. Covers checkpoint behaviour and label transitions."
---

# Handoff Protocol

## Transition Map

| From             | To               | Trigger                                          | Status Change                                          |
| ---------------- | ---------------- | ------------------------------------------------ | ------------------------------------------------------ |
| Human (overseer) | `@researcher`    | Human assigns `role:researcher` + `status:ready` | → `status:in-progress`                                 |
| `@researcher`    | Human (overseer) | Research complete, issues created in backlog     | → `status:backlog` on new issues                       |
| Human (overseer) | `@builder`       | Human assigns `role:builder` + `status:ready`    | → `status:in-progress`                                 |
| `@builder`       | `@tester`        | Implementation complete                          | → `status:testing`                                     |
| `@tester`        | `@reviewer`      | All tests pass                                   | → `status:in-review`                                   |
| `@tester`        | `@builder`       | Tests fail                                       | → `status:ready` (returns to builder)                  |
| `@reviewer`      | `@builder`       | Changes required                                 | → `status:ready` (returns to builder)                  |
| `@reviewer`      | **CHECKPOINT**   | Review approved                                  | → `status:deploy-ready` + `checkpoint:approval-needed` |
| Human (overseer) | `@deployer`      | Human removes checkpoint, invokes deployer       | → `status:in-progress`                                 |
| `@deployer`      | **CHECKPOINT**   | Ready to deploy                                  | → `checkpoint:approval-needed`                         |
| `@deployer`      | `@builder`       | Pipeline tests fail                              | → `status:ready` (returns to builder)                  |
| `@deployer`      | `@researcher`    | Post-deploy monitoring feedback                  | Creates new `status:backlog` issues                    |

## Standard Handoff Procedure

When completing your work and handing off to the next agent:

1. **Comment on the issue** with a summary of what you did, decisions made, and anything the next agent needs to know.
2. **Update the status label** — remove the current status label and add the next one (see Transition Map above).
3. **Update the role label** — remove your `role:*` label and add the next agent's `role:*` label.
4. **Hand off** — the next agent in the chain will pick up the issue based on its new labels.

## Checkpoint Behaviour

Checkpoints are stages where human approval is required before proceeding. There are two checkpoints in the workflow:

### Checkpoint 1: Post-Review (Reviewer → Deployer)

When the reviewer approves work:

1. Add the `checkpoint:approval-needed` label to the issue.
2. Change status to `status:deploy-ready`.
3. Comment: summarise the review outcome, confirm all checks passed, state that human approval is needed.
4. **STOP.** Do not hand off to the deployer. Wait for the human to remove `checkpoint:approval-needed` and invoke `@deployer`.

### Checkpoint 2: Pre-Deploy (Deployer → Production)

When the deployer has a passing pipeline and is ready to deploy:

1. Add the `checkpoint:approval-needed` label to the issue.
2. Comment: summarise pipeline status, list what will be deployed, confirm readiness.
3. **STOP.** Wait for the human to remove `checkpoint:approval-needed` before proceeding with deployment.

## Returning Work

When work needs to go back to a previous stage (e.g., tests fail, review requests changes):

1. **Comment on the issue** explaining what failed and what needs to change. Be specific — include error messages, failing test names, or review feedback.
2. **Update the role label** back to the previous agent's role (e.g., `role:builder`).
3. **Update the status label** to `status:ready`.
4. The previous agent will pick it up again on their next cycle.

## Rules

- Never skip a stage. Work must flow through the full pipeline.
- Never remove `checkpoint:approval-needed` yourself — only the human overseer does this.
- Always comment before handing off — the next agent (or human) needs context.
- If you are unsure which stage comes next, consult the Transition Map above.
