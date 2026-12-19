# Test doubles

## Where

Double only at **system edges**:

- external APIs (payment, email, third parties);
- the database (prefer a real test database or an in-memory fake);
- time and randomness;
- the file system (sometimes);
- the ports a SPEC names in §17.

Call your own modules, classes and internal collaborators for real. A double between two pieces of your own code hides exactly the integration bugs the test should catch, and couples the test to the implementation.

## Which double

Use the simplest one that does the job, in this order:

1. **Real implementation**: highest confidence.
2. **Fake**: a working lightweight version (an in-memory repository, a local server).
3. **Stub**: returns canned data, no behaviour.
4. **Mock**: verifies calls. Use sparingly, only where the call itself is the observable outcome (an email sent, a charge made) and no fake can show it.

Reach past the real thing only when it is slow, non-deterministic, or has side effects you cannot control.

**Crash and rollback are tested at the real boundary.** An injected exception is not process termination, and a mocked transaction call is not a database rollback. Use the real database and a real failure.

## Mock drift

A double that returns, raises or writes something the real dependency never would makes the test pass against behaviour that does not exist. Its behaviour needs an independent source of truth too, like any expected value:

- a recorded real response;
- the dependency's docs or published types;
- a contract test that runs the same expectations against the real thing.

Error cases count: if the real API returns a 429 with a `Retry-After` header, the double does too, not a generic exception.

## Designing for doubles

**Pass dependencies in.** A function that builds its own client cannot be given a double.

```typescript
// Easy to double
function processPayment(order, paymentClient) {
  return paymentClient.charge(order.total);
}

// Hard to double
function processPayment(order) {
  const client = new StripeClient(process.env.STRIPE_KEY);
  return client.charge(order.total);
}
```

**One function per external operation**, not a generic fetcher. Each double then returns one shape, setup has no conditional logic, and the test shows which operations it exercises.

```typescript
// GOOD
const api = {
  getUser: (id) => fetch(`/users/${id}`),
  createOrder: (data) => fetch("/orders", { method: "POST", body: data }),
};

// BAD: the double needs branching on the endpoint
const api = { fetch: (endpoint, options) => fetch(endpoint, options) };
```

**Time and randomness are inputs.** Pass a clock and a seeded generator; never read the system clock inside the logic under test.
