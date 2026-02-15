# Python Dev Kit for Claude Code

A DevSync configuration package that installs Python development standards, tooling, and automation into your project for use with Claude Code and other AI coding assistants.

## What This Package Provides

This package contains a curated set of instructions, tools, and resources for Python development teams. When installed, your AI assistant will follow consistent Python conventions across your project.

### Components

**Instructions** -- Coding standards installed as AI assistant rules:

- **python-style** -- Type hints, black formatting, ruff linting, and modern Python 3.10+ patterns including structural pattern matching, `list[str]` syntax, and dataclass usage.
- **pytest-patterns** -- Best practices for pytest including fixtures, parametrize, conftest organization, and test structure conventions.
- **fastapi-conventions** -- FastAPI project layout, dependency injection, Pydantic model patterns, and API versioning conventions.

**MCP Servers** -- Tool integrations:

- **filesystem** -- Filesystem MCP server configuration for navigating project files directly from Claude Code.

**Hooks** -- Automated checks:

- **pre-commit** -- Runs ruff and black checks before each commit to enforce code quality.

**Commands** -- Slash commands:

- **/test** -- Run pytest with coverage reporting via a `/test` slash command in Claude Code.

**Resources** -- Starter files:

- **.gitignore** -- Standard Python .gitignore covering virtualenvs, build artifacts, IDE files, and common Python tool outputs.
- **pyproject-template.toml** -- Starter `pyproject.toml` with black, ruff, mypy, and pytest configuration pre-configured.

## Installation

### Prerequisites

Install DevSync (the `aiconfig` CLI):

```bash
pip install devsync
```

### Install the Package

From your project root, run:

```bash
aiconfig package install ./devsync-python-package --ide claude
```

To install from a cloned copy or local path, point to the directory containing `ai-config-kit-package.yaml`.

### Conflict Resolution

If files already exist in your project, you can control behavior with the `--conflict` flag:

```bash
# Skip existing files (default)
aiconfig package install ./devsync-python-package --ide claude --conflict skip

# Overwrite existing files
aiconfig package install ./devsync-python-package --ide claude --conflict overwrite

# Rename new files to avoid conflicts
aiconfig package install ./devsync-python-package --ide claude --conflict rename
```

### Force Reinstall

To reinstall all components even if the package is already tracked:

```bash
aiconfig package install ./devsync-python-package --ide claude --force
```

## IDE Compatibility

| Component      | Claude Code | Cursor | Cline | Windsurf | Copilot | Roo Code | Kiro | Codex CLI |
|----------------|-------------|--------|-------|----------|---------|----------|------|-----------|
| Instructions   | Yes         | Yes    | Yes   | Yes      | Yes     | Yes      | Yes  | Yes       |
| MCP Servers    | Yes         | No     | No    | No       | No      | Yes      | No   | No        |
| Hooks          | Yes         | No     | No    | No       | No      | No       | No   | No        |
| Commands       | Yes         | No     | No    | No       | No      | Yes      | No   | No        |
| Resources      | Yes         | Yes    | Yes   | Yes      | No      | Yes      | Yes  | Yes       |

This package is designed primarily for Claude Code, which supports all component types. When installed to other IDEs, unsupported components are automatically skipped.

## Managing the Package

List installed packages:

```bash
aiconfig package list
```

Uninstall the package:

```bash
aiconfig package uninstall python-dev-kit
```

## License

MIT
