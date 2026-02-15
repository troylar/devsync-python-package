# Python Coding Style Guide

## Python Version

Target Python 3.10+ as the minimum version. Use modern syntax and features available in 3.10 and later.

## Type Hints

All functions and methods must have complete type annotations for parameters and return values. Use built-in generic types introduced in Python 3.10:

- Use `list[str]` instead of `typing.List[str]`
- Use `dict[str, int]` instead of `typing.Dict[str, int]`
- Use `tuple[int, ...]` instead of `typing.Tuple[int, ...]`
- Use `str | None` instead of `typing.Optional[str]`
- Use `str | int` instead of `typing.Union[str, int]`

For complex types, import from `typing` only when necessary: `TypeVar`, `Protocol`, `TypeAlias`, `TypeGuard`, `Literal`, `Annotated`.

Always annotate class attributes and instance variables. Use `ClassVar[T]` for class-level attributes that should not be set on instances.

## Formatting and Linting

- **Formatter**: black with a line length of 120 characters
- **Linter**: ruff with rule sets E, F, I, N, W enabled
- **Import sorting**: Use ruff's isort-compatible rules (I) -- imports are grouped as stdlib, third-party, local with a blank line between each group

Never disable linting rules inline unless there is a documented reason. If suppression is necessary, add a comment explaining why.

## Data Modeling

Use `dataclasses` for plain data containers. Use `@dataclass(frozen=True)` when instances should be immutable. Use `@dataclass(slots=True)` for performance-sensitive data classes on Python 3.10+.

Use Pydantic `BaseModel` when you need validation, serialization, or schema generation (especially for API boundaries). Do not mix dataclasses and Pydantic models for the same purpose within a module.

Use `enum.Enum` or `enum.StrEnum` for fixed sets of constants. Never use raw strings or integers as sentinel values.

## Function Design

- Prefer early returns to reduce nesting depth
- Limit functions to a single responsibility
- Keep functions under 30 lines when practical; extract helpers for complex logic
- Use keyword-only arguments (after `*`) for functions with more than 3 parameters
- Use `**kwargs` sparingly and only when forwarding to another function
- Never use mutable default arguments (`def f(items=[])` is a bug)

## Naming Conventions

- `snake_case` for functions, methods, variables, and module names
- `PascalCase` for classes
- `UPPER_SNAKE_CASE` for module-level constants
- Prefix private attributes and methods with a single underscore
- Never use double underscore name mangling unless solving a concrete inheritance conflict

## Error Handling

- Catch specific exceptions, never bare `except:` or `except Exception:`
- Use custom exception classes inheriting from a project-level base exception
- Include context in error messages -- what failed and what input caused it
- Use `raise ... from e` to preserve exception chains
- Never silently swallow exceptions; at minimum log them

## String Handling

- Use f-strings for interpolation
- Use `pathlib.Path` for all filesystem paths, not `os.path`
- Use `textwrap.dedent` for multi-line string literals in code

## Iteration and Collections

- Use list/dict/set comprehensions when they fit on one line and remain readable
- Use generator expressions for large sequences to avoid memory overhead
- Prefer `collections.defaultdict` and `collections.Counter` over manual dict accumulation
- Use `itertools` for complex iteration patterns instead of nested loops

## Imports

- Never use wildcard imports (`from module import *`)
- Import modules, not individual names, when the module name provides useful context (e.g., `import os` not `from os import path`)
- Group imports: stdlib, blank line, third-party, blank line, local

## Documentation

- Add docstrings to all public functions, classes, and modules using Google style
- Docstrings should describe what the function does, not how it does it
- Include `Args:`, `Returns:`, and `Raises:` sections when applicable
- Do not add inline comments that restate the code; comment only non-obvious logic
