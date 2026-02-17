# Hacker News Launch Content

## Title Options (Show HN format)

**Recommended:**
```
Show HN: Webhook Debugger – Self-hosted webhook inspector with 90-day history (Cloudflare Workers + D1)
```

**Alternative:**
```
Show HN: I built a webhook debugger that stores 90 days of history on Cloudflare D1
```

---

## First Comment Template

Post this immediately after submission as the first comment:

---

I built this after spending too many hours debugging webhook integrations. The problem is always the same: you're integrating Stripe/GitHub/Slack webhooks, something goes wrong, and by the time you check, the payload is gone or truncated in logs.

**What it does:**
- Gives you a unique URL to receive webhooks
- Stores everything: headers, body, query params (up to 1MB per webhook)
- Keeps 90 days of history (7 days free tier)
- Full-text search across all payloads using SQLite FTS5
- One-click replay to forward webhooks to any URL
- Auto-detects source (Stripe, GitHub, Shopify, etc.) and verifies signatures

**Tech stack:**
- Cloudflare Workers (edge runtime)
- D1 (SQLite at the edge)
- TypeScript
- FTS5 for search
- GitHub OAuth

**Why self-hostable:**
The hosted version is at https://webhook-debugger.workers.dev, but you can deploy your own instance to your Cloudflare account in about 5 minutes. Your webhook data stays in your own D1 database.

Some interesting constraints I worked with:
- No external search service - FTS5 handles everything up to 100K records
- No JWT - using HMAC-signed session tokens for simplicity and revocability
- Single Workers script - no microservices, just routing

Free tier: 1 endpoint, 7-day history
Pro: 10 endpoints, 90-day history ($9/mo)

Would love feedback from anyone who deals with webhooks regularly. What's your current debugging workflow?

GitHub: https://github.com/brancogao/webhook-debugger

---

## Best Posting Times (Pacific Time)

| Day | Time (PT) | Reasoning |
|-----|-----------|-----------|
| Tuesday | 9:00 AM | Peak HN traffic, early enough to accumulate upvotes |
| Wednesday | 9:00 AM | Same reasoning, slight edge over Thursday |
| Thursday | 8:30 AM | Slightly earlier to catch the morning crowd |

**Avoid:** Monday (slow start), Friday (weekend mentality), weekends (lower engagement)

**Recommended:** Tuesday 9:00 AM PT

---

## HN Community Notes

### What HN likes:
- Technical details about the implementation
- Self-hostable / open source angle
- Solving a real pain point (webhook debugging is universal)
- Honesty about constraints and trade-offs

### What HN dislikes:
- Marketing language ("revolutionary", "game-changing")
- Hiding pricing
- Closed source with no self-host option
- Over-claiming ("AI-powered", "blazingly fast")

### Prepare for these questions:
1. "Why not use RequestBin/Webhook.site?" - Emphasize 90-day history, self-hosting, search
2. "Why Cloudflare?" - Cost, edge performance, D1 is perfect for this use case
3. "How do you verify signatures?" - Auto-detect source, verify against known signature patterns
4. "What about privacy?" - Self-host option, data in your own D1

---

## Post-Submission Checklist

- [ ] Submit between 8:30-9:00 AM PT on Tuesday/Wednesday
- [ ] Post first comment within 1 minute of submission
- [ ] Monitor for first 2 hours and respond to comments
- [ ] Have answers ready for common questions
- [ ] Check GitHub link works
- [ ] Check demo site works
