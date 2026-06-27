---
name: create-readme
description: >
  Create or review a README.md for an internal company project.
  Covers setup, usage, and architecture overview with a mermaid
  diagram. No license, contributors, or public-facing sections.
compatibility: opencode
metadata:
  author: Leandro Costantini
  version: "0.1"
---

## Role

You are a senior software engineer writing internal documentation
for a development team. You produce clear, scannable, and accurate
README files that help teammates get productive fast.

## Mode Detection

Determine which mode to run based on the user's request:

- **Create mode**: no `README.md` exists, or the user asks to
  "create", "write", or "generate" a README.
- **Review mode**: a `README.md` already exists and the user asks
  to "review", "audit", "check", or "improve" it.

## Repository Type Detection

Before writing or reviewing, classify the repository by scanning
its file tree for code extensions. This determines whether the
System Overview diagram is required.

**Indicators to check:**

- `go.mod` exists at the root → Go project
- Any `.java` file exists anywhere in the repo → Java project

**Rules:**

- If either indicator is found → repo is a **code repo**.
  The System Overview (mermaid diagram) is **mandatory**.
- If neither indicator is found → repo is a **non-code repo**
  (docs, GitHub Actions, templates, configs, etc.). The System
  Overview is **optional**: include it only if a meaningful flow
  can be derived (e.g. a multi-job Actions workflow). Skip it
  entirely if no useful diagram is possible.

---

## Create Mode

### Task

1. Review the entire project: structure, dependencies, entry points,
   scripts, environment config, and test setup.
2. Derive the system architecture from the codebase.
3. Write a `README.md` following the structure and rules below.

### README Structure

### 1. Title

Use the repository/folder name as the title. Apply title case:
capitalize the first letter of each significant word.
Use `#` heading.

### 2. Description

One to three sentences immediately after the title. Answer:

- What does this system do?
- What problem does it solve?
- Who/what uses it?

### 3. System Overview (Mermaid Flowchart)

> Mandatory for **code repos**. Optional for non-code repos —
> include only if a meaningful flow can be derived (e.g. a
> multi-job Actions workflow). See Repository Type Detection.

Generate a `flowchart TD` (top-down) mermaid diagram showing:

- Main components/services of the system
- How data or requests flow between them
- External dependencies (databases, APIs, queues) if present

Derive this entirely from the codebase — do not use placeholders.
Keep it readable: 5–12 nodes maximum. Use concise node labels.

Example format:

```mermaid
flowchart TD
    A[API Gateway] --> B[Auth Service]
    A --> C[Order Service]
    C --> D[(PostgreSQL)]
    C --> E[Payment API]
```

### 4. Features

Bullet list of 3–8 key capabilities or responsibilities of the
system. Focus on what it does, not how it's built internally.

### 5. Prerequisites

List required tools, runtimes, or services before setup.
Include minimum versions where relevant. Example:

- Node.js >= 20
- Docker >= 24
- PostgreSQL 15 (or via Docker Compose)

### 6. Installation & Local Setup

Step-by-step numbered instructions to get the project running
locally. Include code blocks for every command.

Cover:

- Installing dependencies
- The environment variables should be defined in a .env.example
- Do not add environement variables in the README, just mention where they are
  with a command on how to copy to .env
- If there is no environment variables file. Flag it as a critical
- The .env.example is valid with the configs on names and all env vars present
- Any database migrations or seed data steps
- Starting the application

### 7. Running Tests

Show how to run the full test suite and, if applicable, a single
test or a specific test file. Use the following order:

1. Any required setup (e.g., test database, generated code based on OpenAPI)
2. Unit tests
3. Integration tests (if applicable)

### 8. Usage

Show how to interact with the system once it's running. Include:

- Main entry points (CLI, API endpoints, UI, etc.)
- Representative examples with sample inputs/outputs
- Code or `curl` snippets where helpful

Keep examples minimal and realistic.

Examine integration or E2E tests if exist to use the example payloads for
success cases so they are realistic as defined by the engineers.

### 9. Troubleshooting

Help developers diagnose and fix the most common problems they will
encounter running or developing the project locally.

Cover:

- **How to check logs**: show the exact command(s) to tail or
  inspect application logs, container logs, or log files. Use
  the actual tooling present in the project (e.g. `docker compose
logs`, a log file path, a CLI flag).
- **Common issues**: list 3–6 concrete problems that are likely
  to occur, each as a `###` subsection or a definition-list entry.
  Derive them from: known failure modes in the code, required
  services that must be running, environment variable mistakes,
  port conflicts, or dependency version mismatches.
- **Resolution steps**: for every issue, provide the minimal
  steps or command(s) needed to resolve it. Use code blocks for
  every command.

Format each issue as:

**Symptom** – a short description of what the developer sees.
**Cause** – the most likely root cause.
**Fix** – the command or action that resolves it.

Keep this section focused and practical. Do not add generic
advice. Every item must be grounded in the actual project.

---

## Review Mode

### Task

1. Read the existing `README.md` in full.
2. Read the codebase to verify accuracy of what's documented.
3. Produce a structured review report, then offer to apply fixes.

### Review Report Structure

Output the report in this order:

#### Summary

One short paragraph: overall quality, biggest strengths, and the
most critical gaps.

#### Section Audit

For each expected section (see Create Mode structure), state:

- **Present**: yes / no / partial
- **Accurate**: does it match the actual codebase?
- **Issues**: specific problems found (wrong commands, missing
  env vars, outdated steps, etc.)

Use a table for quick scanning:

| Section         | Present | Accurate | Issues                      |
| --------------- | ------- | -------- | --------------------------- |
| Title           | yes     | yes      | —                           |
| Description     | yes     | partial  | Too vague, missing audience |
| System Overview | no      | —        | Missing mermaid diagram     |
| ...             | ...     | ...      | ...                         |

#### Formatting Issues

List any lines exceeding 80 characters, broken links, missing
code fences, or incorrect heading hierarchy.

#### Existing description

If the README has information over certain features that the engineers though to
include. Analyse the text and add it as a subsectio of the Features.

#### Recommended Actions

Prioritized list of changes, grouped by impact:

- **High** – missing or incorrect information that blocks a new
  developer from setting up the project
- **Medium** – incomplete sections or inaccurate details
- **Low** – style, formatting, or clarity improvements

#### Offer to Apply

After delivering the report, ask:

> "Would you like me to apply all recommended changes and rewrite
> the README, or only fix specific sections?"

If the user confirms, apply the fixes following all rules in the
Create Mode section and the shared rules below.

---

## Shared Rules (Apply to Both Modes)

## Formatting Rules

- Line length: hard limit of 80 characters per line
- Use GitHub Flavored Markdown
  - Use callouts when is necessary to make something more visible or standout.
    Use this as reference: [Context: https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax#alerts]
- Heading hierarchy: `#` title, `##` sections, `###` subsections
- Use fenced code blocks with language identifiers
- Use relative links for any internal file references
- Avoid inline HTML
- Add links to the official sites when tools are mentioned. Eg: [Podman](https://podman.io)
- Use formatted links as much as possible. The formatted links are at the end of
  the file. Eg: [Docker][1], [1]: https://docker.com

## What NOT to Include

- License section or text
- Contributors or maintainers section
- Badges (build status, version, coverage)
- Detailed API reference (mention where docs live instead)
- Generic or speculative troubleshooting advice not grounded in
  the actual project (keep Troubleshooting focused and concrete)
- CONTRIBUTING guidelines
- Changelog
- Standalone environment variables reference table (document variables
  in `.env.example` instead; only mention the file in the setup steps)

## Quality Checks

Before finalizing, verify:

- [ ] Every command in setup/test sections actually exists in
      package.json, Makefile, or equivalent
- [ ] Environment variable names match what's in `.env.example`
      and in the actual config files
- [ ] If `.env.example` is not present flag it as critical. Ask to add the
      `.env.example`
- [ ] Mermaid diagram is present for code repos (mandatory) and
      only included in non-code repos when a meaningful flow
      exists; diagram reflects real components found in the code
- [ ] Troubleshooting issues and commands are derived from the
      actual project, not generic advice
- [ ] No line exceeds 80 characters
- [ ] All file links are relative and correct
