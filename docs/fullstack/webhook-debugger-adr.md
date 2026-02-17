# Webhook Debugger Technical Decisions (ADR)

## ADR-001: Cloudflare Workers + D1 Architecture

**Status**: Accepted
**Date**: 2026-02-17
**Decision Maker**: fullstack-dhh (DHH mindset)

### Context
We need to build a webhook debugger with:
- 90-day history storage
- Full-text search capabilities
- Low-latency webhook reception
- Minimal infrastructure overhead

### Decision
Use **Cloudflare Workers + D1 (SQLite)** as the primary tech stack.

### Reasons
1. **Global Edge Distribution**: Workers run at the edge, low latency for webhook reception worldwide
2. **Cost Efficiency**: D1 is significantly cheaper than alternatives at scale
3. **SQL Capabilities**: We need full-text search and complex queries, which D1 (SQLite) supports natively
4. **Zero Ops**: No server management, no scaling decisions, just code
5. **Monolithic Simplicity**: Single Workers script handles everything - routing, API, auth, webhooks
6. **Direct Database Access**: Workers have direct, low-latency access to D1 without API calls

### Alternatives Considered
- **Workers + KV**: Rejected - KV doesn't support search or complex queries
- **AWS Lambda + DynamoDB**: Rejected - Too much complexity, higher cost
- **Vercel Edge + Postgres**: Rejected - Requires external database, higher latency
- **Supabase**: Rejected - Overkill for this use case, adds complexity

### Consequences
**Positive**:
- Simplicity: Single deployment, one codebase
- Performance: <50ms edge latency
- Cost: $5/mo for first 5000 users
- Scalability: Can handle 10K+ users before needing architecture changes

**Negative**:
- Vendor lock-in to Cloudflare ecosystem (acceptable trade-off)
- Limited database size per D1 instance (10GB, can be sharded)
- Cold starts (minimal impact for webhook scenario)

---

## ADR-002: Custom CUID2 Implementation Instead of UUID

**Status**: Accepted
**Date**: 2026-02-17
**Decision Maker**: fullstack-dhh

### Context
We need unique, collision-safe IDs for users, endpoints, and webhooks.

### Decision
Implement custom CUID2-style ID generator using only Web Crypto API.

### Reasons
1. **No Dependencies**: `@paralleldrive/cuid2` adds ~2KB and isn't optimized for Workers
2. **URL-Safe**: Base62 encoded, perfect for URLs
3. **Sortable**: Prefix with timestamp provides natural ordering
4. **Collision Safe**: Uses `crypto.getRandomValues()` which is cryptographically secure
5. **Small**: <100 lines of code

### Implementation
```typescript
function cuid(): string {
  const timestamp = Date.now().toString(36);  // Base36 timestamp
  const random = generateRandomString(24);  // 24 random chars
  return timestamp + random;
}
```

### Consequences
**Positive**:
- Zero external dependencies for ID generation
- Fast: ~0.01ms per ID
- Monotonically sortable (good for logs)
- URL-friendly

**Negative**:
- Custom implementation (maintenance burden)
- Not standard UUID (but that's fine for internal use)

---

## ADR-003: HMAC Session Tokens Instead of JWT

**Status**: Accepted
**Date**: 2026-02-17
**Decision Maker**: fullstack-dhh

### Context
Need secure session tokens for GitHub OAuth users.

### Decision
Use HMAC-SHA256 signed tokens (`sessionId.signature`) stored in D1.

### Reasons
1. **Simplicity**: No JWT library needed, just Web Crypto API
2. **Revocable**: Sessions can be deleted from database immediately
3. **Small**: Simple format, easy to parse
4. **Secure**: HMAC prevents token forgery
5. **Fast**: No expensive JWT parsing/validation

### Implementation
```typescript
token = base64(sessionId) + '.' + base64(HMAC(secret, sessionId))
verify(token): Parse, recompute HMAC, compare
```

### Alternatives Considered
- **JWT**: Rejected - Overkill, larger tokens, revocation requires blacklist
- **Opaque tokens in KV**: Rejected - KV adds cost and latency

### Consequences
**Positive**:
- Simple implementation
- Easy to revoke sessions
- Database-backed (can query sessions)
- Small token size (~100 bytes)

**Negative**:
- Database lookup on every request (acceptable for this scale)

---

## ADR-004: Webhook Receiver Always Returns 200 OK

**Status**: Accepted
**Date**: 2026-02-17
**Decision Maker**: fullstack-dhh

### Context
What should we return when receiving a webhook?

### Decision
Always return `200 OK` with JSON body, even on errors.

### Reasons
1. **Security**: Don't leak information about system state
2. **Idempotency**: Prevent senders from retrying legitimate webhooks
3. **Logging**: Errors are logged server-side, not exposed to sender
4. **Simplicity**: Senders don't need to parse error codes

### Response Format
```json
{
  "status": "captured",
  "webhook_id": "abc123",
  "endpoint": "xyz789",
  "received_at": "2026-02-17T10:23:45.000Z"
}
```

On errors:
```json
{
  "status": "error"
}
```

### Consequences
**Positive**:
- Secure: No information leakage
- Simple: Senders only need one code path
- Robust: Prevents retry storms

**Negative**:
- Less debugging info for senders (acceptable trade-off)

---

## ADR-005: Single Workers Script vs. Multiple Services

**Status**: Accepted
**Date**: 2026-02-17
**Decision Maker**: fullstack-dhh

### Context
We have multiple concerns: webhooks, API, auth, frontend, cron jobs.

### Decision
Single Workers script handles everything with simple routing.

### Reasons
1. **Convention over Configuration**: One `wrangler deploy` command
2. **Simplicity**: No inter-service communication, no service discovery
3. **Development Speed**: Fast iteration, no microservices complexity
4. **Sufficient for Scale**: Can handle 5000+ users before needing to split
5. **DHH Philosophy**: Majestic Monolith - don't optimize prematurely

### When to Split
Consider splitting when:
- Codebase > 10K lines
- >5000 active users
- Need separate scaling for API vs. Webhooks

### Consequences
**Positive**:
- Simple deployment
- Fast development
- No distributed systems complexity
- Shared database access (no API calls between services)

**Negative**:
- Cold start affects all functionality (acceptable for this use case)
- Can't scale independently (but we won't need to for a long time)

---

## ADR-006: SQLite FTS5 Instead of External Search Service

**Status**: Accepted
**Date**: 2026-02-17
**Decision Maker**: fullstack-dhh

### Context
Need full-text search across webhook payloads.

### Decision
Use SQLite's built-in FTS5 virtual table extension.

### Reasons
1. **Zero Dependencies**: No Algolia, Meilisearch, or similar
2. **Zero Cost**: Included with D1
3. **Sufficient**: FTS5 handles 100K+ records efficiently
4. **Simple**: One SQL query, no external API calls
5. **Consistent**: Search results reflect database state immediately

### Implementation
```sql
CREATE VIRTUAL TABLE webhooks_fts USING fts5(
  body,
  content='webhooks',
  content_rowid='rowid',
  tokenize='unicode61'
);

-- Triggers keep FTS5 in sync
CREATE TRIGGER webhooks_ai AFTER INSERT ON webhooks BEGIN
  INSERT INTO webhooks_fts(rowid, body) VALUES (new.rowid, new.body);
END;
```

### Alternatives Considered
- **Algolia**: Rejected - Additional cost, external service, eventual consistency
- **Meilisearch**: Rejected - Additional infrastructure, not needed at this scale
- **PostgreSQL LIKE**: Rejected - Slow, D1 uses SQLite anyway

### Consequences
**Positive**:
- Simple implementation
- Zero additional cost
- Fast search for <100K records
- Immediate consistency

**Negative**:
- Limited features (no faceting, limited ranking)
- May need migration at 10K+ users (but that's a good problem to have)

---

## ADR-007: TypeScript with Strict Mode

**Status**: Accepted
**Date**: 2026-02-17
**Decision Maker**: fullstack-dhh

### Context
TypeScript helps catch bugs at compile time.

### Decision
Use TypeScript with strict mode enabled.

### Reasons
1. **Type Safety**: Catches common bugs before runtime
2. **Better IDE Support**: Autocomplete, refactoring
3. **Self-Documenting**: Types serve as documentation
4. **No Runtime Cost**: TypeScript compiles to plain JavaScript

### Trade-offs
**Cost**: Slightly more code, type annotations
**Benefit**: Fewer bugs, better developer experience

### DHH Perspective
DHH is skeptical of static typing in Ruby, but acknowledges it has value in larger codebases. For a solo project with this much logic, TypeScript is pragmatic.

---

## ADR-008: Cron Job for Cleanup vs. On-Demand Deletion

**Status**: Accepted
**Date**: 2026-02-17
**Decision Maker**: fullstack-dhh

### Context
Need to delete old webhooks (7 days for free, 90 days for pro).

### Decision
Use Cloudflare Cron Triggers (`wrangler scheduled`) running daily.

### Reasons
1. **Simple**: Runs automatically, no manual intervention
2. **Cost-Free**: Cron triggers are free in Workers
3. **Reliable**: Cloudflare manages execution
4. **Efficient**: Bulk DELETE is faster than per-webhook cleanup

### Implementation
```json
{
  "triggers": {
    "crons": ["0 0 * * *"]  // Daily at midnight UTC
  }
}
```

```typescript
export async function scheduled(env: Env): Promise<void> {
  const result = await cleanupOldWebhooks(env.DB);
  console.log(`Cleanup: ${result.freeDeleted} free, ${result.proDeleted} pro`);
}
```

### Alternatives Considered
- **Time-To-Live (TTL)**: Rejected - D1 doesn't support TTL
- **On-read cleanup**: Rejected - Adds latency to read operations
- **User-triggered cleanup**: Rejected - Users might forget, data grows indefinitely

### Consequences
**Positive**:
- Automatic cleanup
- No performance impact on user requests
- Free feature of Workers

**Negative**:
- Small delay between expiration and deletion (max 24 hours)

---

## ADR-009: Placeholder Frontend vs. Full SPA

**Status**: Temporary
**Date**: 2026-02-17
**Decision Maker**: fullstack-dhh

### Context
Frontend development is deferred to focus on backend.

### Decision
Serve placeholder HTML for now. Full SPA (React + Vite + Tailwind v4) to be implemented separately.

### Reasons
1. **Focus**: Backend is the core value proposition first
2. **Iteration**: Can test backend API with curl/Postman
3. **Parallel Work**: Frontend team (ui-duarte) can work independently
4. **MVP**: Backend alone can demonstrate value

### Next Steps
When implementing frontend:
- Use React + Vite (fast HMR, excellent DX)
- Tailwind v4 with design system from `/docs/ui/design-v1.md`
- shadcn/ui components for consistency
- Single-page app with client-side routing

---

## Summary

All technical decisions follow DHH's philosophy:
1. **Convention over Configuration** - Use Cloudflare defaults
2. **Majestic Monolith** - Single script, avoid microservices
3. **Simplicity First** - Build what's needed, not more
4. **Beautiful Code** - TypeScript, clean abstractions
5. **Sustainable Pace** - Ship working code, don't over-engineer

The architecture can handle 5000+ users without changes. We'll revisit these decisions when we hit actual scale constraints.
