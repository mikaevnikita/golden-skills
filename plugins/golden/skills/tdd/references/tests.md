# Good and bad tests

The examples use TypeScript for illustration; the rules hold in any language.

## Behaviour through the interface

A good test drives the public interface at a seam and asserts what a caller can observe. It reads like a specification and survives any refactor that keeps behaviour.

```typescript
// GOOD: observable behaviour
test("user can check out with a valid cart", async () => {
  const cart = createCart();
  cart.add(product);
  const result = await checkout(cart, paymentMethod);
  expect(result.status).toBe("confirmed");
});

// BAD: implementation detail
test("checkout calls paymentService.process", async () => {
  await checkout(cart, payment);
  expect(mockPayment.process).toHaveBeenCalledWith(cart.total);
});
```

Verify through the interface, not a side channel:

```typescript
// BAD: bypasses the interface
await createUser({ name: "Alice" });
const row = await db.query("SELECT * FROM users WHERE name = ?", ["Alice"]);
expect(row).toBeDefined();

// GOOD: the interface proves it
const user = await createUser({ name: "Alice" });
expect((await getUser(user.id)).name).toBe("Alice");
```

**Implementation-coupled** tells: mocks of internal collaborators, tests of private methods, assertions on call counts or order, a database query instead of the interface, a name that says HOW rather than WHAT. The test breaks when you refactor and behaviour has not changed.

**State, not interactions.** Assert the outcome (the sorted list, the stored and retrievable record, the returned error), not which methods were called on the way.

## Independent expected values

A **tautological** test computes the expected value the way the code does, so it passes by construction and can never disagree with the code.

```typescript
// BAD
const items = [{ price: 10 }, { price: 5 }];
expect(calculateTotal(items)).toBe(items.reduce((s, i) => s + i.price, 0));

// GOOD: an independent literal
expect(calculateTotal([{ price: 10 }, { price: 5 }])).toBe(15);
```

Sources of truth: a literal from the spec (SPEC §21), a worked example, a recorded response, a known-good output. If there is none, write no test (SKILL.md, "Is a test possible?").

## Shape

- **Arrange, Act, Assert**: setup, one action, then the checks, visibly separate.
- **One concept per test.** `rejects empty titles`, `trims whitespace`, `enforces max length` are three tests, not one `validates titles`. Several assertions on the same outcome are fine.
- **Names read as a specification**: `rejects an expired coupon (S-4)`, `completing a completed task is a no-op`. Not `works`, `handles errors`, `test 3`.
- **DAMP over DRY.** Each test tells its whole story; repeat the input shape rather than hide it in a shared helper the reader has to trace. Helpers that build valid defaults are fine; helpers that hide what the test varies are not.

## Hard to fool

Unit tests can all pass while the feature is broken. Ask of each important behaviour: **what could look right and still be wrong?** Then pick the kind of test that answers it. Keep the set small.

- **Property test**: for a domain invariant (a balance never goes negative, encode then decode returns the input, a sort is ordered and a permutation). Generated inputs, the invariant as the assertion, a fixed seed so a failure replays.
- **Differential test**: for a migration, a refactor or a rewrite. The same inputs through the old and the new code, outputs compared. Record the old outputs before you change anything; they are the source of truth.
- **Characterization test**: before changing code that has no tests, pin what it does now, odd parts and bugs included; it passes on the current code. Note the bugs instead of fixing them in the same change.
- **One end-to-end test** for a key scenario, through the real flow. One, not one per case; the cases live at faster seams. A browser-driven one: use the browser-testing skill if the frontend module is installed; otherwise write it with the project's existing E2E tool, at user-visible locators, no fixed sleeps.

## Hygiene

| Problem | Fix |
|---|---|
| Flaky: timing, real clock, unseeded randomness, network | Inject the clock, seed the randomness, double the network at the boundary. Wait on a condition, never a sleep. |
| Order-dependent: passes alone, fails in the suite | Each test sets up and tears down its own state; no shared mutable fixtures. |
| Snapshot abuse: big snapshots nobody reads | Snapshot only small output where every change is reviewed; otherwise assert the fields that matter. |
| Testing the framework or a library | Test your code's behaviour; trust the dependency or pin its contract with a contract test. |
| Skipped or focused tests to get green | Never. A test that cannot pass is a finding to report. |
