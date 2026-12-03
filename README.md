# Agent workspace

A workspace for building software agentically in a multi-repo project.  
Takes the form of a "Lead" with whom you interact to design and spec work.  
The Lead manages coding agents

## Prerequisites

* A signed-in Claude Code session (tested with 2.1.333)  
* git and bash.  
* Stack dependencies
* `gh` installed and authorised locally [optional]

## Steps

* Get a copy. You can press the "Use this template" button on GitHub, then clone your new repo or:    
  `gh repo create <name-your-workspace> --template TomChaton/agent-workspace --private --clone
`
* Import a repository [optional for multi-repo projects]  
  `bash scripts/import-repo.sh <git-url-or-path>`
  or 
 `bash scripts/import-repo.sh --new <name>` for an empty one.  
  Repeat for each repo.
* **Check the permissions.**  
  Open [.claude/settings.json](.claude/settings.json) and add your stack's install, test and lint commands to the allow list if they aren't there.   
A code agent cannot run any command that isn't listed.
* Start the lead. Run `claude` from the workspace root and accept the trust prompt.
* **Describe what you want built**. The lead designs it with you, writes a ticket in tickets/, and waits for you to say which ticket to start.

## Useful things to know

**What the import does:** it adds BRIEFING.md and ARCHITECTURE.md from the templates if they're missing and commits them locally.  
**Private repos**: cloning uses existing git credentials; the workspace doesn't handle tokens.  
**BRIEFING.md and ARCHITECTURE.md** start as boilerplate. Filling them in for the imported repo makes a good first ticket.  
**When will you be prompted**: before a merge, before the Lead edits `ARCHITECTURE.md` or `BRIEFING.md`, and before a worktree or branch is removed.
**Nothing is pushed by an agent. Pushing and merging are your responsibility.**

## Roles

- **Product owner**: (you!). You decide what is built, in what order, and whether the code is merged.
- **Technical lead**: the Claude Code session you talk to, run from this folder.  
  Designs with you, writes tickets, dispatches code agents and reviews
  their work. Does not write code.   
  Instructions: `CLAUDE.md`.
- **Code agent**: started by the lead for one ticket. Each agent can modify only one repo.  
  Instructions: `.claude/agents/code.md`.

## The loop

1. Design in conversation with the lead.
2. The lead writes a ticket in `tickets/`.
3. You set its priority and say when to start.
4. A code agent implements it on its own branch and reports back.
5. The lead reviews the branch against the ticket and summarises.
6. You read the diff and decide whether it merges.

## Layout

| Path | Holds |
| --- | --- |
| `CLAUDE.md` | The lead's instructions. |
| `.claude/agents/code.md` | The code agent's instructions |
| `.claude/settings.json` | What the agents may do without asking, must ask for, and may never do |
| `tickets/` | One markdown file per ticket; `TEMPLATE.md` is the starting point |
| `templates/` | Boilerplate `BRIEFING.md` and `ARCHITECTURE.md` for an imported repo |
| `repos/` | The repositories being worked on; not tracked by this one |
| `scripts/import-repo.sh` | Adds a repository to `repos/` |

Each imported repo carries three documents: a README for people, an
`ARCHITECTURE.md` for agents describing the system as it is, and a
`BRIEFING.md` recording decisions and why they were taken.
