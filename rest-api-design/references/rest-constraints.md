# REST Architectural Constraints

Source: Wikipédia, _Representational state transfer_
(<https://fr.wikipedia.org/wiki/Representational_state_transfer>), after Roy
Fielding's 2000 thesis, chapter 5
(<https://ics.uci.edu/~fielding/pubs/dissertation/top.htm>).

REST is an architectural **style**, not a protocol or standard (unlike SOAP).
It reuses existing standards: HTTP, URI, JSON, XML. Breaking any mandatory
constraint means the API is not RESTful, only "HTTP-based".

## The six constraints

| Constraint                  | Rule                                                                   | What it buys                                                 | Design check                                                                     |
| --------------------------- | ---------------------------------------------------------------------- | ------------------------------------------------------------ | -------------------------------------------------------------------------------- |
| Client-server               | UI and data storage are separate                                       | Portable clients; server and clients evolve independently    | No server-rendered client assumptions in the API contract                        |
| Stateless                   | Each request carries all the context it needs; no server session state | Visibility, fault tolerance, horizontal scaling              | Auth via a bearer token on every request; no "current step" stored server-side   |
| Cache                       | Responses state whether they are cacheable                             | Fewer round trips, better latency and scale                  | Set `Cache-Control` / `ETag` on `GET`; mark private or volatile data `no-store`  |
| Layered system              | A client cannot tell whether it talks to the origin or an intermediary | Load balancers, shared caches and gateways slot in invisibly | No behaviour that depends on a direct connection (client IP, sticky sessions)    |
| Uniform interface           | Same small set of operations on every resource (see below)             | Simplicity, decoupling                                       | Verbs from the standard table; no per-resource custom operations                 |
| Code on demand (_optional_) | Server may send executable code (JavaScript) to extend the client      | Simpler clients                                              | Rarely relevant to JSON APIs; it reduces visibility, which is why it is optional |

### Uniform interface: four sub-constraints

1. **Resource identification** — each resource has a URI. The resource is
   distinct from its representation (a DB row served as JSON or XML).
2. **Manipulation through representations** — a representation holds enough
   to modify or delete the resource (include `id`, and `ETag` for writes).
3. **Self-descriptive messages** — each message says how to read it:
   `Content-Type`, status code, cache headers.
4. **HATEOAS** — from one entry URI, the client follows server-provided
   links to discover actions; it does not hard-code URL structure. See
   [Collections and navigation](collections-and-navigation.md#hateoas).

## Properties the constraints target

Performance, scalability, simplicity, evolvability (update components while
running), visibility of interactions to intermediaries, portability,
reliability.

## Common violations

- **Session IDs in URIs** — Fielding's own example; breaks shared caching and
  server scalability.
- **Cookies carrying application state** — drift from client state, opaque to
  intermediaries, privacy and security risk. Use explicit tokens and
  resource state instead.
- **Verbs in URLs** (`/getUser`) — operations outside the uniform interface;
  that is RPC.
- **No cache metadata** — intermediaries cannot cache safely.

## Maturity: how RESTful is the API?

Richardson maturity model: level 0 one endpoint (RPC over HTTP) → 1 resources
→ 2 HTTP verbs and status codes → 3 hypermedia (HATEOAS). Most production APIs
stop at level 2; this skill's defaults target level 2, with level 3 via `Link:`
headers when clients benefit from discoverability.

## Method semantics

`GET` and `HEAD` are safe; `GET`, `PUT`, `DELETE` are idempotent; `POST` and
`PATCH` are not (hence `Idempotency-Key`). Only `GET`/`HEAD` responses are
cached by default; `POST` responses only with explicit freshness headers
([RFC 9110](https://www.rfc-editor.org/rfc/rfc9110)).

## Further reading

- Roy Fielding, _REST APIs must be hypertext-driven_
  (<https://roy.gbiv.com/untangled/2008/rest-apis-must-be-hypertext-driven>)
  — the author's own test for "RESTful".
- Martin Fowler, _Richardson Maturity Model_
  (<https://martinfowler.com/articles/richardsonMaturityModel.html>).
- RFC 9110, HTTP Semantics (<https://www.rfc-editor.org/rfc/rfc9110>) and
  RFC 9111, HTTP Caching (<https://www.rfc-editor.org/rfc/rfc9111>).
- RFC 6570, URI Templates (<https://www.rfc-editor.org/rfc/rfc6570>) — for
  hypermedia links.
