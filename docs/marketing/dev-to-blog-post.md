---
title: "I Built a Webhook Debugger on Cloudflare Workers + D1 (And Why You Should Consider This Stack)"
published: false
description: How I built a self-hosted webhook inspector with 90-day history using Cloudflare Workers, D1 (SQLite at the edge), and FTS5 full-text search.
tags: webhooks, cloudflare, sqlite, typescript
cover_image: https://raw.githubusercontent.com/brancogao/webhook-debugger/main/docs/assets/cover.png
---

Every developer who has worked with webhooks knows the pain. You're integrating Stripe, GitHub, or Slack webhooks, and something goes wrong. Did the webhook arrive? What did the payload look like? Why is the signature validation failing?

You need a tool to capture and inspect these requests. But most solutions feel wrong.

## The Problem with Existing Solutions

There are two types of webhook tools:

1. **SaaS services** like Requestbin or Webhook.site. They're convenient, but your webhook data sits on someone else's server. For anything involving payments or sensitive data, this is a non-starter.

2. **Self-hosted solutions** that require a VPS, Docker, PostgreSQL, Redis, and a deployment pipeline you have to maintain. Suddenly a simple debugging tool becomes infrastructure.

Neither option felt right. I wanted something I could deploy in minutes, own completely, and forget about. No VPS to patch, no containers to orchestrate, no database to babysit.

## Enter Cloudflare Workers + D1

Cloudflare Workers is serverless, but not the AWS Lambda kind. It runs at the edge, scales automatically, and costs pennies. D1 is SQLite on Cloudflare's edge network. Together, they form something remarkable: a full-stack application with zero infrastructure.

Here's what the entire architecture looks like:

```
┌─────────────────────────────────────┐
│         Cloudflare Edge             │
│                                     │
│   Webhook Receiver (Workers)        │
│   • POST /hook/{path}               │
│   • Auto-detect source              │
│   • Store to D1                     │
│                                     │
│   D1 Database (SQLite)              │
│   • FTS5 full-text search           │
│                                     │
└─────────────────────────────────────┘
```

That's it. No load balancers, no auto-scaling groups, no connection pooling drama. One deployment unit, one bill, one thing to think about.

## The Code Speaks for Itself

Receiving a webhook is straightforward:

```typescript
export async function receiveWebhook(
  request: Request,
  path: string,
  db: D1Database
): Promise<ReceiveWebhookResult> {
  const endpoint = await getEndpointByPath(db, `/hook/${path}`);

  if (!endpoint || !endpoint.is_active) {
    return { success: false, error: 'Endpoint not found' };
  }

  const body = await request.text();
  const source = detectSource(request.headers); // Auto-detect Stripe, GitHub, etc.

  await createWebhook(db, {
    id: cuid(),
    endpoint_id: endpoint.id,
    method: request.method,
    source,
    headers: headersToJson(request.headers),
    body: body.substring(0, 1024 * 1024), // 1MB limit
  });

  return { success: true };
}
```

The D1 database operations look like any SQLite code you've written:

```typescript
export async function getWebhooksByEndpointId(
  db: D1Database,
  endpointId: string,
  options: { limit?: number; offset?: number } = {}
): Promise<Webhook[]> {
  const result = await db.prepare(`
    SELECT * FROM webhooks
    WHERE endpoint_id = ?
    ORDER BY received_at DESC
    LIMIT ? OFFSET ?
  `).bind(endpointId, options.limit ?? 50, options.offset ?? 0).all<Webhook>();

  return result.results;
}
```

## FTS5 for Full-Text Search

One pleasant surprise: D1 supports SQLite FTS5 out of the box. Full-text search across webhook payloads with a virtual table and three triggers:

```sql
CREATE VIRTUAL TABLE webhooks_fts USING fts5(
    body,
    content='webhooks',
    content_rowid='rowid',
    tokenize='unicode61'
);

CREATE TRIGGER webhooks_ai AFTER INSERT ON webhooks BEGIN
    INSERT INTO webhooks_fts(rowid, body) VALUES (new.rowid, new.body);
END;

CREATE TRIGGER webhooks_ad AFTER DELETE ON webhooks BEGIN
    INSERT INTO webhooks_fts(webhooks_fts, rowid, body)
    VALUES('delete', old.rowid, old.body);
END;

CREATE TRIGGER webhooks_au AFTER UPDATE ON webhooks BEGIN
    INSERT INTO webhooks_fts(webhooks_fts, rowid, body)
    VALUES('delete', old.rowid, old.body);
    INSERT INTO webhooks_fts(rowid, body) VALUES (new.rowid, new.body);
END;
```

Now searching for a specific payment ID across thousands of webhooks is instant:

```typescript
export async function searchWebhooks(
  db: D1Database,
  endpointId: string,
  query: string
): Promise<Webhook[]> {
  const result = await db.prepare(`
    SELECT w.*
    FROM webhooks w
    JOIN webhooks_fts fts ON w.rowid = fts.rowid
    WHERE w.endpoint_id = ? AND webhooks_fts MATCH ?
    ORDER BY w.received_at DESC
  `).bind(endpointId, query).all<Webhook>();

  return result.results;
}
```

No Elasticsearch. No Algolia. Just SQLite doing what SQLite does best.

## The Deployment Experience

Deploying is a single command: `npm run deploy`. That's it. Cloudflare handles SSL, DDoS protection, global distribution, and scaling. The free tier includes 100,000 requests per day. For a webhook debugger, that's effectively unlimited.

Compare this to the traditional self-hosted path: provision a VPS, install Docker, configure nginx, set up Let's Encrypt, configure PostgreSQL backups, set up monitoring, and hope nothing breaks at 3 AM.

### Quick Deploy Steps

```bash
# 1. Clone and install
git clone https://github.com/brancogao/webhook-debugger.git
cd webhook-debugger && npm install

# 2. Set up Cloudflare (free tier works)
npx wrangler login
npx wrangler d1 create webhook-debugger-db

# 3. Configure and deploy
# Update wrangler.jsonc with your database_id
npm run deploy

# Done! Your webhook debugger is live.
```

## What You Give Up

To be fair, this approach has tradeoffs:

- **Cold starts**: Workers can have cold start latency, though it's measured in milliseconds
- **D1 limitations**: 500MB database size limit on free tier, 5GB on paid
- **Vendor lock-in**: You're tied to Cloudflare's ecosystem

But for a webhook debugger? These are acceptable constraints. The 5GB limit translates to roughly 50,000 webhooks at 100KB each. And the vendor lock-in is mitigated by using standard SQLite—migrating off D1 means exporting a SQL dump.

## Features

- **Unique Webhook URLs** - Generate unique endpoints instantly
- **90-Day History** - Pro users retain webhooks for 90 days (free: 7 days)
- **One-Click Replay** - Forward webhooks to any target URL
- **Full-Text Search** - Search across all webhook payloads instantly
- **Auto Source Detection** - Automatically identifies Stripe, GitHub, Shopify, Slack, etc.
- **GitHub OAuth** - No passwords required
- **Self-Hostable** - Deploy to your own Cloudflare account

## The Verdict

Cloudflare Workers + D1 represents a compelling middle ground between SaaS convenience and self-hosted control. You own your data, control your deployment, and pay virtually nothing for infrastructure.

For tools like webhook debuggers—where data sovereignty matters but the complexity doesn't justify a full infrastructure setup—this stack is hard to beat.

---

The full source code is available at [github.com/brancogao/webhook-debugger](https://github.com/brancogao/webhook-debugger). Deploy your own instance in 5 minutes and stop sending your webhook data to third-party services.

Questions? Feedback? Drop a comment below or open an issue on GitHub.
