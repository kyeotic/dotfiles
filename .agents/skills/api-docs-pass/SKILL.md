---
name: api-docs-pass
description: Do an API and inline documentation pass over the current diff, bringing doc comments up to public developer documentation quality and making new or changed names idiomatic for the language. Use when asked for an API pass, a docs pass, or to document or review the naming of a diff.
---

Do an API and documentation pass on all of the diff. The documentation is inline: doc comments in the code, not separate files.

The diff is the work under discussion. If that is not clear from the conversation, use the current branch's changes against its base, uncommitted changes included.

## Documentation

Document it in the idiomatic fashion for the language (Go doc comments, JSDoc/TSDoc, Rust `///`, Python docstrings, and so on), as if this were going to be released as public developer documentation.

It should be high quality, readable and well explained without being complicated:

- Say what the thing does and what a caller needs to know to use it, not how the body works line by line
- Avoid em dashes
- Avoid overusing semicolons
- Avoid jargon. Use the plain word when there is one
- Match the conventions of the surrounding code and the language's standard library

## Naming

Make sure any new or changed variable, function, class, type, etc. names are idiomatic for the language. In Go, for example, that means short receiver names, no `Get` prefix on getters, initialisms in consistent case, and no stutter between package and identifier.

Rename what falls short, updating every reference. If a rename would change a public API that already has callers outside the diff, raise it instead of applying it.
