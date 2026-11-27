# Reasonable Doubt

**An open spec for business policies AI agents can be held to.**

Read it at [reasonabledoubt.dev](https://reasonabledoubt.dev). Status: **Draft v0.1** (26 November 2026).

Policy engines such as Cedar and OPA check amounts, dates and roles well, but they can't answer a question that needs judgment, such as "does this invoice describe the work in the purchase order?" Decision models can answer with a probability, then stop: thresholds, escalation and audit are left to each customer.

Reasonable Doubt defines the missing layer:

- **Semantic predicates:** one scoped yes/no question per judgment call, with declared inputs and a pinned model version.
- **Thresholds priced by cost:** the policy owner states what a wrong yes, a wrong no and a human review cost; the thresholds follow, then get qualified on labeled data.
- **Escalation only when doubt matters:** uncertain facts are tried both ways against the policy. A person is asked one specific question only when the answers differ.
- **Replayable evidence:** one hash-chained record per decision, which an auditor can replay to the same result.

An implementation that conforms to the spec is a **Reasonable Doubt gate**.

## What's in this repo

| Path | Contents |
| --- | --- |
| [`spec/v0.1.md`](spec/v0.1.md) | The spec text, the source of truth |
| [`examples/invoice/`](examples/invoice/) | The worked example: predicate, Cedar policy and evidence record |
| [`docs/`](docs/) | The website: landing page and playground at `/`, the spec at `/v0.1/`, its Markdown at `/v0.1/spec.md`, and `/llms.txt` for AI tools |
| [`CHANGELOG.md`](CHANGELOG.md) | Changes between versions |

## Feedback

This is a first draft, and it gets better when people who run payments, approvals and agent platforms try to break it.

- **Questions and proposals:** [open an issue](https://github.com/reasonabledoubt-dev/spec/issues/new/choose).
- **Open-ended discussion:** [Discussions](https://github.com/reasonabledoubt-dev/spec/discussions).
- **Not on GitHub?** Message the editor, [Velmurugan Kandasamy, on LinkedIn](https://www.linkedin.com/in/velmurugankandasamy).

See [CONTRIBUTING.md](CONTRIBUTING.md) for how changes are made.

## License

- Spec text and website content: [CC BY 4.0](LICENSE).
- Code and example files: [Apache 2.0](LICENSE-CODE).
