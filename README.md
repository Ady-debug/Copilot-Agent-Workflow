# Multi-Agent Workflow for VS Code Copilot

A reusable multi-agent workflow that turns GitHub Issues into a structured software delivery pipeline. Five AI agents (Researcher, Builder, Tester, Reviewer, Deployer) operate on issues via VS Code Copilot Chat, with a human overseer controlling priorities and approvals.

## Prerequisites

- [VS Code](https://code.visualstudio.com/) with [GitHub Copilot](https://marketplace.visualstudio.com/items?itemName=GitHub.copilot) and [GitHub Copilot Chat](https://marketplace.visualstudio.com/items?itemName=GitHub.copilot-chat) extensions
- [GitHub CLI](https://cli.github.com/) (`gh`) — for creating labels
- A bash-compatible shell (macOS/Linux terminal, or WSL/Git Bash on Windows)
- A GitHub repository with Issues enabled

## Quick Start

### 1. Configure for your project

Edit `project.env` with your repository details:

```env
REPO_OWNER="your-github-username"
REPO_NAME="your-repo-name"
DEFAULT_BRANCH="main"
```

### 2. Render templates

This substitutes your config values into all the agent, instruction, and script files:

```bash
bash scripts/render-templates.sh
```

### 3. Create GitHub labels

The workflow uses a structured label taxonomy for routing work between agents. Create them all at once (requires the [GitHub CLI](https://cli.github.com/)):

```bash
gh auth login
bash scripts/setup-labels.sh
```

### 4. Set up the MCP server

The agents interact with GitHub Issues via the GitHub MCP server. This is already configured in `.vscode/mcp.json` and works automatically with VS Code Copilot Chat.

### 5. Kick off a session

Open VS Code Copilot Chat and run the **kickoff** prompt:

1. Open the Command Palette (`Cmd+Shift+P`)
2. Select **Chat: Run Prompt**
3. Choose **kickoff**

This invokes the Researcher agent to scan your backlog and present a status dashboard of all open issues grouped by status.

## How the Workflow Operates

### Agents

| Agent        | Role                                   | Picks up issues labelled                |
| ------------ | -------------------------------------- | --------------------------------------- |
| `researcher` | Research, analysis, backlog creation   | `role:researcher` + `status:ready`      |
| `builder`    | Implementation                         | `role:builder` + `status:ready`         |
| `tester`     | Unit, integration, E2E, security tests | `role:tester` + `status:testing`        |
| `reviewer`   | Code review and quality gate           | `role:reviewer` + `status:in-review`    |
| `deployer`   | CI/CD pipeline and deployment          | `role:deployer` + `status:deploy-ready` |

### Pipeline

```
Human (overseer)
  │
  ├─► @researcher ──► creates backlog issues ──► Human grooms & assigns
  │
  └─► @builder ──► @tester ──► @reviewer ──► 🛑 CHECKPOINT ──► @deployer ──► 🛑 CHECKPOINT ──► Production
         ▲            │            │                                  │
         └────────────┘            │                                  │
         (tests fail)              └──────────────────────────────────┘
                                   (changes required / pipeline fails)
```

There are two **checkpoints** where the human must approve before work continues:

1. **Post-review** — Reviewer adds `checkpoint:approval-needed`. Human removes it and invokes the Deployer.
2. **Pre-deploy** — Deployer adds `checkpoint:approval-needed`. Human removes it to authorise production deployment.

### Labels

| Category   | Labels                                                                                                                             |
| ---------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| Type       | `type:epic`, `type:feature`, `type:story`, `type:task`, `type:bug`                                                                 |
| Role       | `role:researcher`, `role:builder`, `role:tester`, `role:reviewer`, `role:deployer`                                                 |
| Status     | `status:backlog`, `status:ready`, `status:in-progress`, `status:in-review`, `status:testing`, `status:deploy-ready`, `status:done` |
| Priority   | `priority:high`, `priority:medium`, `priority:low`                                                                                 |
| Checkpoint | `checkpoint:approval-needed`                                                                                                       |

## Project Structure

```
├── project.env                              # Config: repo owner, name, branch
├── scripts/
│   ├── render-templates.sh                  # Generates files from *.template
│   └── setup-labels.sh                      # Creates GitHub labels (generated)
│   └── setup-labels.sh.template
├── .github/
│   ├── copilot-instructions.md              # Global agent instructions (generated)
│   ├── copilot-instructions.md.template
│   ├── agents/
│   │   ├── researcher.agent.md              # Agent personas & workflows (generated)
│   │   ├── builder.agent.md
│   │   ├── tester.agent.md
│   │   ├── reviewer.agent.md
│   │   ├── deployer.agent.md
│   │   └── *.agent.md.template              # Source templates for each agent
│   ├── instructions/
│   │   ├── github-workflow.instructions.md  # Issue hierarchy & conventions (generated)
│   │   ├── github-workflow.instructions.md.template
│   │   └── handoff-protocol.instructions.md # Agent transition rules (no template needed)
│   └── prompts/
│       ├── kickoff.prompt.md                # Session kickoff prompt (generated)
│       └── kickoff.prompt.md.template
├── .vscode/
│   └── mcp.json                             # GitHub MCP server config
├── docs/
│   ├── PROJECT.md                           # Project context (maintained by researcher)
│   └── TEAM-LORE.md                         # Team culture & conventions
```

### Template system

Files containing repo-specific values (`Ady-debug`, `My_Website`, `main`) have a corresponding `.template` file with placeholders:

| Placeholder          | Value from `project.env` |
| -------------------- | ------------------------ |
| `{{REPO_OWNER}}`     | `REPO_OWNER`             |
| `{{REPO_NAME}}`      | `REPO_NAME`              |
| `{{DEFAULT_BRANCH}}` | `DEFAULT_BRANCH`         |

**Always edit the `.template` files**, not the generated output. Then run `bash scripts/render-templates.sh` to regenerate.

Files without templates (`handoff-protocol.instructions.md`, `TEAM-LORE.md`, `PROJECT.md`, `mcp.json`) contain no repo-specific values and can be edited directly.

## Embedding in a New Project

1. Copy the entire directory structure into your new repo.
2. Edit `project.env` with the new repo details.
3. Run `bash scripts/render-templates.sh`.
4. Run `bash scripts/setup-labels.sh` to create labels on the new GitHub repo.
5. Update `docs/PROJECT.md` with your project's tech stack and context.
6. Open Copilot Chat and run the **kickoff** prompt to start.

## Key Documentation

| File                                                    | Purpose                                         |
| ------------------------------------------------------- | ----------------------------------------------- |
| `docs/PROJECT.md`                                       | Tech stack, architecture decisions, constraints |
| `docs/TEAM-LORE.md`                                     | Team culture, conventions, decision log         |
| `.github/instructions/github-workflow.instructions.md`  | Issue creation patterns and label rules         |
| `.github/instructions/handoff-protocol.instructions.md` | Agent transition map and checkpoint behaviour   |
