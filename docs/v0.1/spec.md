# Reasonable Doubt v0.1

**An open spec for business policies AI agents can be held to.**

- Status: Draft
- Published: 26 November 2026
- Editor: [Velmurugan Kandasamy](https://www.linkedin.com/in/velmurugankandasamy)
- This version: [reasonabledoubt.dev/v0.1/](https://reasonabledoubt.dev/v0.1/) ([Markdown](https://reasonabledoubt.dev/v0.1/spec.md))
- Feedback: [github.com/reasonabledoubt-dev/spec/issues](https://github.com/reasonabledoubt-dev/spec/issues)
- License: [CC BY 4.0](https://github.com/reasonabledoubt-dev/spec/blob/main/LICENSE)

## Abstract

Reasonable Doubt is an open spec for the judgment calls inside business policy. Hard facts come from systems of record, one scoped question goes to a model, and the costs a policy owner sets decide when to act, refuse, or ask a person one specific question. A person is asked only when doubt would change the outcome.

## Contents

1. [Scope](#1-scope)
2. [Terms](#2-terms)
3. [Reference architecture](#3-reference-architecture)
4. [Predicates](#4-predicates)
5. [Thresholds](#5-thresholds)
6. [Resolution](#6-resolution)
7. [Escalation](#7-escalation)
8. [Evidence record](#8-evidence-record)
9. [Conformance](#9-conformance)
10. [Security](#10-security)
11. [Worked example](#11-worked-example)
12. [Open issues](#12-open-issues)
13. [Related work](#13-related-work)

## 1. Scope

Policy engines such as Cedar and OPA check amounts, dates and roles well, but they cannot answer a question that needs judgment, such as "does this invoice describe the work in the purchase order?" Decision models can answer that question with a probability, then stop: thresholds, escalation and audit are left to each customer. Teams fill the gap with untested glue that the policy owner cannot read.

This spec defines the missing layer: how a judgment call is declared, how its answer becomes a fact, when a person must be asked, and what is recorded so any decision can be replayed.

**In scope:** semantic predicates, cost-priced thresholds, qualification, resolution of uncertain facts, escalation, the evidence record and conformance.

**Not in scope:** the rule language (use Cedar, OPA or similar), the model or vendor that answers predicates, agent identity, and turning policy documents into rules automatically. Reasonable Doubt sits beside a policy engine; it does not replace one.

## 2. Terms

**Conventions.** The key words "MUST", "MUST NOT", "SHOULD", "SHOULD NOT" and "MAY" in this document are to be interpreted as described in BCP 14 ([RFC 2119](https://www.rfc-editor.org/rfc/rfc2119), [RFC 8174](https://www.rfc-editor.org/rfc/rfc8174)) when, and only when, they appear in all capitals, as shown here.

| Term | Meaning |
| --- | --- |
| **Owner** | The person accountable for a policy, typically a controller or a finance, legal or risk lead. The owner sets costs; engineers do not. |
| **Gate** | The enforcement point in front of a system of record, such as a payments, ERP or HR API. Every agent passes through it, whoever built the agent. An implementation that conforms to this spec is a Reasonable Doubt gate. |
| **Predicate** | One yes/no question that needs judgment, with declared inputs, an engine, a pinned model version and costs. |
| **Engine** | Anything that answers a predicate with a probability `p` that the answer is yes: a decision model, a classifier or an LLM behind an adapter. |
| **Band** | The value a predicate's answer becomes: `yes`, `no` or `unsure`. |
| **Fact** | A yes/no value the policy reads. Facts come from systems of record, from predicate bands, or from a reviewer's answer. Nothing the agent says is a fact. |
| **Outcome** | `permit`, `deny` or `indeterminate`. Indeterminate means a person is asked. |
| **Evidence record** | One append-only, hash-chained record per decision, sufficient to replay it. |

## 3. Reference architecture

The gate sits in front of the system of record, so every agent passes through it, whoever built the agent. The owner configures it offline; nothing the agent says is treated as a fact.

```
                         Reasonable Doubt gate
 Agent  --proposes-->  +--------------------------+  <-- facts in, permitted action out -->  System of record
 (any vendor           | Predicates | Engine      |  <-- scoped question, p ------------->  Engine
  or in-house)         | Resolver   | Evidence log|  <-- one question, answer ----------->  Reviewer
                       +--------------------------+         (only when doubt changes the outcome)
                                    ^
                Set offline by the owner, then versioned:
                predicate spec, policy in Cedar or OPA, costs and calibration
```

These are roles, not products: any vendor's agent, engine or system of record can fill each box.

## 4. Predicates

A predicate is the only place judgment enters a decision. It is short enough for the owner to read and sign off.

```yaml
predicates:
  - id: invoice_matches_po
    owner: "Controller, Accounts Payable"
    question: "Does the invoice describe the work in the purchase order?"
    options:
      yes: "The invoice line describes the same goods or services as the PO."
      no: "The invoice describes different, extra, or unrelated work."
    inputs: [invoice_line, po_description]   # the engine sees only these
    engine: decision_model
    model_version: "jev-1.13"                 # pinned; "latest" is rejected
    costs:
      false_yes: 4800   # expected loss when a mismatched invoice is paid
      false_no: 150     # late fee and vendor friction when a valid one is held
      review: 25        # one reviewer answering one question
    segments: [vendor_category, language]
```

- A predicate MUST ask exactly one yes/no question, with the meaning of each answer written out.
- It MUST declare its `inputs`. The gate MUST pass the engine only those fields, taken from the request or systems of record.
- It MUST pin `model_version`. A floating version such as `latest` MUST be rejected.
- It MUST state `false_yes`, `false_no` and `review` costs in one currency, set by the owner.
- Any change to the question, options, inputs, engine, model version or costs MUST produce a new predicate fingerprint, recorded in every evidence record that uses it.
- It SHOULD declare `segments`: the fields across which accuracy is checked separately (section 5).

## 5. Thresholds

Thresholds are not tuned by hand. They follow from the owner's costs, by choosing the action with the lowest expected cost: acting costs `(1 − p) × false_yes`, refusing costs `p × false_no`, and asking costs `review`.

```
yes   when p ≥ 1 − review / false_yes
no    when p ≤ review / false_no
otherwise unsure
```

For the sample invoice predicate this gives yes at `p ≥ 0.995` and no at `p ≤ 0.17`. Money leaving the company makes the yes line strict; a cheap review widens the unsure band.

When review is expensive relative to the other costs, the two lines cross and there is no unsure band. The implementation MUST then use the single line `p ≥ false_yes / (false_yes + false_no)` for yes, and no otherwise.

### Qualification

- The formula assumes `p` is calibrated. Before a predicate decides without review, its thresholds MUST be checked on labeled history, separately for each declared segment.
- A segment qualifies when the upper confidence bound on its observed false-yes rate, at the confidence the owner declares (95% by default), is no higher than the rate the costs imply. The same applies to false-no.
- A segment that fails, or has too few labels, MUST treat every answer as `unsure` until it qualifies.
- Changing `model_version` MUST trigger requalification before the new version decides.
- Implementations SHOULD send a random sample of auto-decided cases to review. Without it, only escalated cases are ever labeled, and drift in auto-decisions stays invisible.

## 6. Resolution

The policy itself stays an ordinary Cedar or OPA policy over plain yes/no facts. Judgment is recorded as facts before the policy runs, so the policy is a pure function and every decision can be replayed exactly.

1. The gate builds deterministic facts from systems of record. It MUST NOT treat anything the agent says as a fact.
2. For each predicate the policy references, the gate asks the engine and turns `p` into a band using the predicate's thresholds and qualification state.
3. An engine error, timeout or malformed answer MUST become `unsure`. It MUST NOT become `yes`.
4. The resolver evaluates the policy under every combination of values for the unsure facts.
5. If every combination gives the same outcome, that is the outcome, and no person is asked.
6. If the combinations differ, the outcome is `indeterminate`. The gate escalates the unsure predicates whose value changes the outcome, and only those.

With `k` unsure facts the resolver runs at most `2^k` evaluations. Implementations MAY cap `k`; beyond the cap the outcome MUST be `indeterminate`.

When the outcome is `deny`, the gate SHOULD return reason codes and the predicate ids involved, so the agent can stop or change course. It SHOULD NOT return probabilities or thresholds, which would let an agent probe the lines.

## 7. Escalation

A reviewer answers one question, not the whole case.

- The reviewer MUST receive the predicate's question, its options, the declared inputs side by side and the model's `p`, and nothing the agent wrote beyond those inputs.
- The answer MUST be recorded as a fact with the reviewer's identity and time, then the policy MUST be evaluated again with it.
- Each escalation MUST have a deadline set by the owner. An unanswered escalation MUST resolve to `deny` or a held state, never to `permit`.
- Reviewer answers SHOULD become labeled examples for the next qualification run.
- Implementations SHOULD track reviewers' agreement with later audits, so a reviewer who approves everything shows up.

## 8. Evidence record

Each decision writes one record. Records are append-only and chained: each holds the hash of the one before it. A full sample is in [`examples/invoice/evidence-record.json`](https://github.com/reasonabledoubt-dev/spec/blob/main/examples/invoice/evidence-record.json).

- `record_hash` MUST be the SHA-256 of the record without that field, serialized with [JSON Canonicalization (RFC 8785)](https://www.rfc-editor.org/rfc/rfc8785).
- Replaying a record MUST reproduce its outcome from the recorded facts, bands and answers alone, with no engine call.
- Raw inputs MAY be stored hashed only, to limit personal data in the log.
- Records SHOULD be exportable to the [Judgment Event Protocol](https://datatracker.ietf.org/doc/html/draft-wang-jep-judgment-event-protocol-05) format, so they fit existing decision logs.

## 9. Conformance

| Level | An implementation must |
| --- | --- |
| **Core** | Validate predicates (section 4), derive thresholds from costs (section 5), resolve with fail-closed bands and both readings (section 6), and write replayable, chained evidence (section 8). |
| **Qualified** | Everything in Core, plus per-segment qualification and requalification on model change, random audit sampling, and the full escalation rules in section 7. |

Only a Qualified implementation should be allowed to decide without review on actions that move money. A conformance test suite will accompany v0.2.

## 10. Security

Calibration measures honest error. It does not stop an attacker. An invoice line can carry text written to steer the model toward yes.

- Scoped inputs limit what an attacker can reach, but the declared inputs themselves may be hostile. Every predicate that can lead to `permit` on a money-moving action SHOULD have an adversarial test set, run at qualification.
- The strongest controls belong in deterministic rules. A `forbid` rule over system-of-record facts, such as a recent bank change, cannot be overturned by any model answer or reviewer.
- The gate is only effective if agents cannot reach the system of record around it. Deployment guidance will cover routing at the API gateway or the system of record itself.

## 11. Worked example

An accounts payable agent wants to pay invoice INV-2291 from Northwind IT: $48,000 for "Q3 cloud migration support," against PO-881, which says "Q3 migration consulting." The files are in [`examples/invoice/`](https://github.com/reasonabledoubt-dev/spec/tree/main/examples/invoice).

1. **Agent proposes** `pay_invoice` to the payments API. It never reaches the bank directly.
2. **Gate collects facts** from the ERP: $50,000 left on the PO, vendor not on hold, bank details unchanged.
3. **One predicate asked.** The engine sees only the invoice line and PO description, and answers p = 0.87.
4. **Band: unsure.** 0.87 sits between the no line (0.17) and the strict yes line (0.995).
5. **Readings differ.** Matches: permit. Doesn't match: deny. So a person is asked one question.
6. **Reviewer answers.** The AP manager sees both texts side by side and confirms they match. The payment runs, and one record captures it all.

Change one fact and the same flow ends differently. With p = 0.998 it pays with no reviewer. With p = 0.10 it holds and tells the agent why. If the bank details changed last week, both readings deny, so no model answer or reviewer is needed. If the engine times out, a person is asked, never an automatic payment.

All names and figures in this example are sample values.

## 12. Open issues

- **Cold start.** Proving a 0.5% false-yes rate with confidence takes hundreds of labeled cases per segment, and most segments start with none. What is the right bootstrap: review everything for a set period, borrow labels across similar segments, or something else?
- **Several predicates at once.** Per-predicate thresholds ignore how errors combine. Should v0.2 add a joint risk budget per action?
- **Policy authoring.** v0.1 assumes the owner writes predicates and rules with help. How far can drafts from policy documents go before an owner must review them?
- **Routing.** What deployment patterns make it impossible for vendor agents to bypass the gate?
- **Reviewer quality.** How should automation bias in reviewers be measured and corrected?

## 13. Related work

Reasonable Doubt builds on, and aims to work alongside, these efforts.

- [Sapien](https://arxiv.org/pdf/2610.00797): a stateful policy engine for agents whose semantic predicates ask an LLM a scoped yes/no question and can only narrow what a policy permits.
- [Policy compilation for agentic systems](https://arxiv.org/html/2602.16708): deterministic policy enforcement for agents, with semantic checks treated as plain yes/no.
- [Cost-aware escalation](https://arxiv.org/pdf/2604.08588v1): argues agents must weigh calibrated confidence against error costs when deciding to escalate. Section 5 applies the same principle with owner-set costs.
- [Judgment Event Protocol](https://datatracker.ietf.org/doc/html/draft-wang-jep-judgment-event-protocol-05): an IETF draft log format for agent decisions. Evidence records should export to it.
- [Agent Policy Specification](https://agentpolicyspecification.github.io): a vendor-neutral interception layer between an agent and its model. Complementary: Reasonable Doubt sits at the system of record.
- [Assay](https://lib.rs/crates/assay-core): policy-as-code for agent tool calls, with auditable decisions and replayable evidence, using deterministic gates.
- [Cedar](https://www.cedarpolicy.com) and [OPA](https://www.openpolicyagent.org): the policy languages Reasonable Doubt expects rules to be written in.
- [Agent Control Specification](https://docs.rs/crate/agent_control_specification_core/latest): a deterministic, fail-closed policy decision runtime in Microsoft's Agent Governance Toolkit.
