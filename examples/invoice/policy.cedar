// Reasonable Doubt v0.1 example policy: ordinary Cedar over yes/no facts.
// context.semantic.* facts are filled by the gate from predicate bands
// or reviewer answers before this policy runs. All values are samples.

@id("pay-matched-invoice")
permit (principal, action == Action::"pay_invoice", resource)
when {
  context.amount_within_po &&            // ERP, deterministic
  !context.vendor_on_hold &&             // ERP, deterministic
  context.semantic.invoice_matches_po    // judgment call
};

@id("no-payment-after-bank-change")
forbid (principal, action == Action::"pay_invoice", resource)
when { context.bank_changed_last_30_days };
