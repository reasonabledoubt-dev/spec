# Contributing

Thanks for helping shape Reasonable Doubt. The spec is in early draft, so the most useful contributions right now are not code but evidence: where the spec is wrong, unclear, or unworkable in a real deployment.

## Ways to help

- **Ask a question** when something is unclear. Unclear text is a bug in the spec.
- **Propose a change** with the section, the problem and the text you'd suggest.
- **Tell us you'd use it, or tried it.** Which decision, which systems, and what got in the way. This shapes what v0.2 prioritizes.

Use the issue templates at [github.com/reasonabledoubt-dev/spec/issues/new/choose](https://github.com/reasonabledoubt-dev/spec/issues/new/choose).

## How changes are made

1. Discussion happens in an issue first.
2. Accepted changes land as pull requests against `spec/` and, where needed, `docs/index.html`.
3. Each release gets a version number and a [CHANGELOG](CHANGELOG.md) entry. Published versions are never edited in place; fixes go into the next version.

Normative language follows BCP 14 ([RFC 2119](https://www.rfc-editor.org/rfc/rfc2119), [RFC 8174](https://www.rfc-editor.org/rfc/rfc8174)): MUST, SHOULD and MAY carry their special meaning only in capitals.

## Writing style

- Plain words. A controller and an engineer should both be able to read every section.
- One requirement per bullet.
- Examples use sample values and say so.

## License of contributions

By contributing, you agree that spec text and documentation you contribute are licensed under [CC BY 4.0](LICENSE), and code and examples under [Apache 2.0](LICENSE-CODE).
