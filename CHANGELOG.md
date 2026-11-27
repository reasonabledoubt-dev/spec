# Changelog

## v0.1 (Draft), 26 November 2026

First public draft.

- Semantic predicates with declared inputs, pinned model versions and owner-set costs.
- Thresholds derived from costs, with a single decision line when review is too expensive, and per-segment qualification.
- Resolution under every reading of uncertain facts; escalation only when the outcome depends on them; fail-closed engine errors.
- Escalation rules: one question, deadlines, no automatic permit on timeout.
- Hash-chained, replayable evidence record (RFC 8785 canonical JSON).
- Two conformance levels: Core and Qualified.
- Security considerations and open issues for v0.2.
