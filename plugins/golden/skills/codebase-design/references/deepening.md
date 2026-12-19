# Deepening

How to deepen a cluster of shallow modules, or place a port, given the dependencies. Stay inside the modules the task touches.

## Vocabulary

- **Module**: anything with an interface and an implementation, at any scale: function, class, package, slice across tiers.
- **Interface**: everything a caller must know to use the module correctly: signature, invariants, ordering, error modes, required config, performance.
- **Implementation**: the code inside a module.
- **Depth**: behaviour a caller or test can exercise per unit of interface learned. **Deep**: much behaviour behind a small interface; **shallow**: interface nearly as complex as the implementation.
- **Seam** (Feathers): a place where behaviour can change without editing that place; where an interface lives.
- **Adapter**: a concrete thing satisfying an interface at a seam; a role, not a size (a Postgres repository and an in-memory fake are both adapters).
- **Port**: the interface at a seam to infrastructure, owned by the domain and in its terms.
- **Leverage**: what callers get from depth. **Locality**: what maintainers get: change, bugs and verification stay in one place.
- **API**: a network contract only.

## Dependency categories

Classify each dependency of the candidate. The category decides whether there is a port and how the deepened module is tested across its seam.

### 1. In-process

Pure computation, in-memory state, no I/O. Merge the modules and test through the new interface directly. No port, no adapter: an interface here with one implementation is indirection.

### 2. Local-substitutable

Infrastructure with a local stand-in: a database with a test instance or an embedded engine (PGLite for Postgres), the file system with a temp dir or an in-memory file system.

- It is infrastructure, so it sits **behind a port** owned by the domain, even with one production adapter.
- Domain and use-case tests run against an **in-memory adapter** of that port.
- The **production adapter** gets its own tests against the local stand-in: the real database in the test suite, a real temp dir. That is where queries, transactions, constraints and rollbacks are proven.

Why a port even here: any infrastructure can be swapped without touching the domain, and domain tests stay fast. The local stand-in still matters; it tests the adapter, not the domain.

### 3. Remote but owned

Your own services across the network (internal services, queues you publish to). Define a port at the seam; the deep module owns the logic and gets the transport injected as an adapter. Tests use an in-memory adapter; production uses an HTTP, gRPC or queue adapter. A contract test pins the production adapter to the other service's real API.

### 4. True external

Third-party services you do not control (payments, email, SMS, LLM providers). The domain reaches them through a port; tests use a fake or mock adapter whose behaviour comes from the provider's docs, types or recorded responses, error cases included (mock drift: /tdd `references/mocking.md`). The production adapter validates responses at the system edge.

The clock and randomness count as infrastructure: inject them through a port.

## Seam discipline

- **Inside the domain**, one adapter means a hypothetical seam, two adapters mean a real one. Introduce a seam only when something actually varies across it.
- **At infrastructure**, the port is always there. It already has two adapters: production and the in-memory one the domain tests use.
- **Internal vs external seams.** A deep module may have internal seams that only its own tests use. Keep them out of its interface.
- **A port speaks the domain's language**: `orders.save(order)`, not `db.query(sql)`. One method per operation the domain needs, not a generic pass-through to the client library.
- **Brownfield**: follow the architecture that exists. Add a port where the task touches infrastructure from domain code; do not re-layer untouched code.

## Testing: replace, don't layer

- Write the new tests at the deepened module's interface. The interface is the test surface.
- Once they cover the behaviour, delete the old unit tests on the shallow modules: they pin an implementation that no longer exists.
- Assert observable outcomes through the interface, never internal state.
- A test that must change when only the implementation changes is testing past the interface.
