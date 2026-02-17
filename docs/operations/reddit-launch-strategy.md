# Reddit Launch Strategy

## Timing
- **When**: HN 发布后 24-48 小时
- **Why**: 避免 cross-posting 被检测，给自己时间根据 HN 反馈调整内容

---

## Target Subreddits

### Priority 1 (High Value + Relevant)

| Subreddit | Members | Posting Rules | Best Time (ET) |
|-----------|---------|---------------|----------------|
| r/selfhosted | 800K+ | Self-promo OK with disclosure | Tue-Thu 9-11 AM |
| r/webdev | 1.5M+ | No direct self-promo | Tue-Thu 8-10 AM |
| r/programming | 7M+ | Strict - must be substantial | Tue-Thu 9-11 AM |
| r/node | 200K+ | Projects allowed | Mon-Fri 9 AM |
| r/typescript | 250K+ | Projects allowed | Tue-Thu 10 AM |

### Priority 2 (Niche + Engaged)

| Subreddit | Members | Posting Rules | Best Time (ET) |
|-----------|---------|---------------|----------------|
| r/devtools | 50K+ | Tools welcome | Mon-Fri 10 AM |
| r/cloudflare | 30K+ | Very relevant | Any weekday |
| r/serverless | 100K+ | Projects OK | Tue-Thu 9 AM |
| r/opensource | 400K+ | Must be OSS | Tue-Thu 10 AM |
| r/sideproject | 200K+ | Made for this | Any day |

### Priority 3 (If Bandwidth Allows)

| Subreddit | Members | Notes |
|-----------|---------|-------|
| r/github | 100K+ | GitHub-related tools |
| r/api | 50K+ | API development |
| r/softwarearchitecture | 100K+ | Technical discussion |

---

## Subreddit-Specific Posts

### r/selfhosted

**Title:**
```
[Self-Hosted] Webhook Debugger - Capture and inspect webhooks with 90-day history (Cloudflare Workers + D1)
```

**Body:**
```
Hi r/selfhosted,

I built a self-hostable webhook inspector after getting tired of losing webhook payloads during debugging sessions.

**What it does:**
- Gives you a unique URL to receive webhooks
- Stores everything: headers, body, query params (up to 1MB per webhook)
- Keeps 90 days of history (7 days on free tier)
- Full-text search across all payloads using SQLite FTS5
- One-click replay to forward webhooks to any URL
- Auto-detects source (Stripe, GitHub, Shopify, etc.)

**Why self-host:**
- Your webhook data stays in YOUR D1 database
- No third-party has access to payment webhooks, API keys, etc.
- Full control over retention and storage

**Deployment:**
- Built on Cloudflare Workers + D1
- Deploys in ~5 minutes to your Cloudflare account
- Free tier covers most use cases (100K requests/day, 500MB D1)

**Tech stack:**
- Cloudflare Workers (edge runtime)
- D1 (SQLite at the edge)
- TypeScript
- FTS5 for full-text search

GitHub: https://github.com/brancogao/webhook-debugger

Happy to answer questions or take feature requests!
```

---

### r/webdev

**Title:**
```
I built a webhook debugger because I kept losing Stripe payloads - open sourced it today
```

**Body:**
```
Every webdev who's integrated webhooks knows the pain. Stripe sends a webhook, something breaks, and by the time you check the logs, the payload is gone or truncated.

I built [Webhook Debugger](https://github.com/brancogao/webhook-debugger) to solve this:

- **Capture everything**: headers, body, query params
- **90-day history**: never lose a webhook again
- **Full-text search**: find webhooks by content instantly (SQLite FTS5)
- **One-click replay**: forward to your local dev server or production
- **Self-hostable**: your data stays in your own D1 database

Tech stack is Cloudflare Workers + D1 (SQLite at the edge). Deploys in about 5 minutes if you have a Cloudflare account.

The interesting technical bits:
- FTS5 virtual table for instant search across 100K+ webhooks
- No external search service needed
- HMAC-signed session tokens (no JWT)
- Single Workers script, no microservices

GitHub: https://github.com/brancogao/webhook-debugger

Would love feedback from fellow webdevs who deal with webhooks regularly.
```

---

### r/programming

**Title:**
```
SQLite FTS5 for webhook search: How I built a 90-day webhook debugger without Elasticsearch
```

**Body:**
```
When building a webhook debugger, I needed full-text search across thousands of webhook payloads. My first instinct was to reach for Elasticsearch or Algolia.

But then I remembered: D1 (Cloudflare's SQLite-at-the-edge) supports FTS5 out of the box.

The result: instant search across 100K+ webhooks with zero external dependencies.

**How it works:**

```sql
CREATE VIRTUAL TABLE webhooks_fts USING fts5(
    body,
    content='webhooks',
    content_rowid='rowid',
    tokenize='unicode61'
);

-- Search becomes trivial:
SELECT w.* FROM webhooks w
JOIN webhooks_fts fts ON w.rowid = fts.rowid
WHERE webhooks_fts MATCH 'payment_id_12345'
ORDER BY w.received_at DESC;
```

The triggers keep everything in sync automatically:
- INSERT trigger adds to FTS index
- UPDATE trigger updates the index
- DELETE trigger removes from index

**Why this matters:**
- No separate search service to deploy/maintain
- No additional cost
- SQLite-level reliability
- Works at the edge with Cloudflare D1

The full implementation is open source: https://github.com/brancogao/webhook-debugger

For tools that need search but don't justify a full search infrastructure, FTS5 is underrated.
```

---

### r/typescript

**Title:**
```
Built a webhook debugger in TypeScript - Cloudflare Workers + D1 pattern
```

**Body:**
```
Sharing a TypeScript project pattern that's been working well for me: Cloudflare Workers + D1 for full-stack apps.

Project: [Webhook Debugger](https://github.com/brancogao/webhook-debugger)

**Why this stack:**
- End-to-end TypeScript (frontend + backend + DB queries)
- Type-safe database operations with D1
- Edge deployment with zero cold start anxiety
- Free tier that actually covers real use cases

**Pattern I like:**

```typescript
// Type-safe DB operations
interface Webhook {
  id: string;
  endpoint_id: string;
  method: string;
  source: string;
  headers: string;
  body: string;
  received_at: string;
}

export async function getWebhooksByEndpointId(
  db: D1Database,
  endpointId: string
): Promise<Webhook[]> {
  const result = await db.prepare(`
    SELECT * FROM webhooks
    WHERE endpoint_id = ?
    ORDER BY received_at DESC
    LIMIT 50
  `).bind(endpointId).all<Webhook>();

  return result.results;
}
```

The D1Database type comes from `@cloudflare/workers-types`. Everything stays typed from request to response.

**What's interesting:**
- No ORM needed - raw SQL with TypeScript generics
- FTS5 full-text search built in
- Single deployment unit (no microservices coordination)
- Session tokens with HMAC (avoided JWT complexity)

Full source: https://github.com/brancogao/webhook-debugger

Curious if others are using similar patterns for small-to-medium projects.
```

---

### r/cloudflare

**Title:**
```
Built a webhook debugger on Workers + D1 - 5 minute self-host deployment
```

**Body:**
```
Hi r/cloudflare,

I open-sourced a webhook debugger built entirely on Workers + D1. Thought this community might find it useful or interesting as a reference implementation.

**Project:** https://github.com/brancogao/webhook-debugger

**Architecture:**
- Single Worker handles everything (API + webhook receiving + static assets)
- D1 for storage (users, endpoints, webhooks)
- FTS5 for full-text search
- GitHub OAuth for authentication
- HMAC-signed session cookies

**D1 usage pattern:**
- 3 tables: users, endpoints, webhooks
- FTS5 virtual table for search
- ~500MB free tier = ~50K webhooks at 10KB average

**What works well:**
- Edge performance (no cold start issues)
- Single deployment command
- Free tier covers development and light production use
- SQLite familiarity

**Trade-offs I accepted:**
- 500MB free tier limit (5GB paid)
- Vendor lock-in (mitigated by using standard SQLite)
- No connection pooling drama (it's just SQLite)

If you're looking for a non-trivial Workers + D1 example, this might be useful.

Happy to discuss the implementation details!
```

---

### r/sideproject

**Title:**
```
Show r/sideproject: Webhook Debugger - A weekend project that became my most-used dev tool
```

**Body:**
```
Hey r/sideproject,

Started this as a weekend project to scratch my own itch. Now it's the first thing I set up when starting any webhook integration.

**The problem:**
Every time I integrated Stripe, GitHub, or Slack webhooks, something would break. By the time I checked, the payload was gone from my logs.

**The solution:**
A dedicated webhook catcher that keeps history:
- Unique URL for receiving webhooks
- Stores headers + body + everything
- 90 days of history
- Search across all payloads
- One-click replay to forward anywhere
- Self-host in 5 minutes

**The stack:**
- Cloudflare Workers (free tier)
- D1 / SQLite (free tier)
- TypeScript

**Why I built it this way:**
- Wanted my payment webhook data off third-party servers
- Didn't want to maintain a VPS/Docker/PostgreSQL
- Cloudflare's free tier is generous enough for this use case

Open sourced it today: https://github.com/brancogao/webhook-debugger

No monetization plan yet, just solving a problem I had. Would love feedback from anyone who deals with webhooks!
```

---

## Posting Schedule (After HN Launch)

| Day | Platform | Subreddit/Channel | Time (ET) |
|-----|----------|-------------------|-----------|
| HN+1 | Reddit | r/selfhosted | 10 AM |
| HN+1 | Reddit | r/cloudflare | 2 PM |
| HN+2 | Reddit | r/webdev | 9 AM |
| HN+2 | Reddit | r/typescript | 11 AM |
| HN+3 | Reddit | r/programming | 10 AM |
| HN+3 | Reddit | r/sideproject | 2 PM |
| HN+4 | Reddit | r/opensource, r/devtools | Morning |

---

## Reddit Best Practices

### Before Posting
1. **Check subreddit rules** - Each has different self-promo policies
2. **Participate first** - Comment on other posts, build karma
3. **Disclosure** - Always mention you're the creator
4. **No link shorteners** - Reddit auto-filters them

### During Posting
1. **Respond quickly** - First hour is critical
2. **Be genuine** - No marketing speak
3. **Accept criticism** - Don't get defensive
4. **Answer technical questions** - Show expertise

### After Posting
1. **Don't delete** - Even if downvoted
2. **Update post** - If significant issues found
3. **Thank helpful feedback** - Builds goodwill
4. **Track results** - Stars, traffic, signups

---

## Success Metrics

| Metric | Good | Great | Amazing |
|--------|------|-------|---------|
| Upvotes (r/selfhosted) | 50+ | 200+ | 500+ |
| Upvotes (r/programming) | 100+ | 500+ | 1000+ |
| Comments | 20+ | 50+ | 100+ |
| GitHub Stars (from Reddit) | +30 | +100 | +300 |
| Traffic spike | 500 visits | 2K visits | 5K+ visits |

---

## Common Reddit Questions (Prepare Answers)

### Q: Why not use Webhook.site/RequestBin?
See HN FAQ - similar answers work for Reddit

### Q: What about latency?
```
Workers run at the edge. Typical response time is 10-50ms for webhook receiving. The D1 query adds maybe 5-10ms. For a webhook catcher, this is imperceptible.
```

### Q: Can I use this for production webhooks?
```
Yes, that's the intended use case. The D1 database is durable, and Workers scales automatically. I'd recommend the paid D1 tier ($5/mo) for production to get the 5GB limit and higher read throughput.
```

### Q: What's your monetization plan?
```
Honest answer: I built this for myself first. There's a Pro tier ($9/mo) for 90-day history and 10 endpoints, but the self-hosted version has all the same features. If people find value and want to support development, great. If not, the tool is still useful.
```

---

## Anti-Patterns to Avoid

1. **Spamming multiple subreddits same day** - Reddit detects this
2. **Copy-paste same post** - Customize for each community
3. **Defensive responses** - Kills engagement
4. **Deleting downvoted posts** - Looks worse than leaving it
5. **Ignoring comments** - First hour is critical
6. **Marketing language** - Redditors smell it instantly

---

## Related Files

- HN Launch: `docs/marketing/hn-launch-playbook.md`
- Social Media: `docs/marketing/social-media-templates.md`
- Technical Blog: `docs/fullstack/webhook-debugger-blog-post.md`
