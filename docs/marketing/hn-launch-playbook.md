# HN 发布操作手册

## 当前状态
- **产品**: Webhook Debugger v1.0.0
- **GitHub**: https://github.com/brancogao/webhook-debugger
- **Stars**: 0 (刚发布)
- **Topics**: 已设置 (webhook, cloudflare-workers, d1, etc.)

---

## 发布时间窗口

| 时区 | 时间 | 备注 |
|------|------|------|
| PT (太平洋) | 9:00 AM | **最佳时间** |
| CST (北京) | 1:00 AM + 1 day | PT + 16 小时 |
| UTC | 5:00 PM | - |

**下一个发布窗口:**
- 北京时间 2026-02-18 凌晨 1:00（今晚）
- 距离现在约 7.5 小时

---

## Step-by-Step 操作指南

### Step 1: 打开 HN Submit 页面
```
https://news.ycombinator.com/submit
```

### Step 2: 填写表单
| 字段 | 内容 |
|------|------|
| **Title** | `Show HN: Webhook Debugger – Self-hosted webhook inspector with 90-day history (Cloudflare Workers + D1)` |
| **URL** | `https://github.com/brancogao/webhook-debugger` |

### Step 3: 立即发布首评
点击 Submit 后，立即刷新页面，在评论区粘贴首评（见下方）。

### Step 4: 监控和互动
- 前 2 小时每 15 分钟检查一次
- 回复所有评论（友好、技术性、诚实）
- 准备好回答常见问题

---

## 首评内容 (复制粘贴)

```
I built this after spending too many hours debugging webhook integrations. The problem is always the same: you're integrating Stripe/GitHub/Slack webhooks, something goes wrong, and by the time you check, the payload is gone or truncated in logs.

What it does:
- Gives you a unique URL to receive webhooks
- Stores everything: headers, body, query params (up to 1MB per webhook)
- Keeps 90 days of history (7 days free tier)
- Full-text search across all payloads using SQLite FTS5
- One-click replay to forward webhooks to any URL
- Auto-detects source (Stripe, GitHub, Shopify, etc.)

Tech stack:
- Cloudflare Workers (edge runtime)
- D1 (SQLite at the edge)
- TypeScript + FTS5 for search

Why self-hostable:
The hosted version works, but you can deploy your own instance to your Cloudflare account in about 5 minutes. Your webhook data stays in your own D1 database.

Some interesting constraints:
- No external search service - FTS5 handles everything up to 100K records
- No JWT - using HMAC-signed session tokens
- Single Workers script - no microservices

Free tier: 1 endpoint, 7-day history
Pro: 10 endpoints, 90-day history ($9/mo)

Would love feedback from anyone who deals with webhooks regularly.

GitHub: https://github.com/brancogao/webhook-debugger
```

---

## 常见问题应答库

### Q: Why not use RequestBin/Webhook.site?
```
Two reasons:
1. Data privacy - your webhook payloads (especially payment webhooks) stay on your own database
2. History - most free tools delete after 24-48 hours, this keeps 90 days

Plus: self-hosting takes 5 minutes if you want full control.
```

### Q: Why Cloudflare Workers?
```
Three reasons:
1. Cost - free tier covers most use cases (100K requests/day)
2. Edge performance - low latency globally
3. D1 is perfect for this - SQLite at the edge with FTS5 built-in

No VPS, no Docker, no PostgreSQL to maintain.
```

### Q: How does signature verification work?
```
Auto-detection: looks at User-Agent and common headers (Stripe-Signature, X-Hub-Signature, etc.)

Then verifies using the endpoint's configured secret. Supports HMAC-SHA256 (GitHub, Stripe) and HMAC-SHA1 (legacy).

Planning to add more providers based on feedback.
```

### Q: What about scaling?
```
D1 free tier: 500MB (roughly 50K webhooks at 10KB each)
D1 paid: 5GB (500K webhooks)

Workers: 100K requests/day free, unlimited paid

The 90-day TTL keeps things manageable. Most users won't hit limits.
```

### Q: Why $9/mo for Pro?
```
Honest answer: it covers the D1 paid tier costs with some margin.

The real value is time saved debugging. One saved debugging session = worth it.

Also: you can always self-host and get the same features for free.
```

---

## 发布后 24 小时检查清单

- [ ] HN 发布完成
- [ ] 首评已发布
- [ ] 前 2 小时监控完成
- [ ] 回复所有评论
- [ ] 检查 GitHub Stars 变化
- [ ] 准备 Day 2 Reddit 发布

---

## 成功指标

| 指标 | 及格 | 优秀 | 梦幻 |
|------|------|------|------|
| HN 排名 | 前 2 页 | 前 10 | 首页前 5 |
| GitHub Stars | +20 | +100 | +500 |
| HN Points | 50+ | 150+ | 300+ |
| 评论数 | 10+ | 30+ | 50+ |

---

## 相关文件

- 社交媒体模板: `docs/marketing/social-media-templates.md`
- Reddit 策略: `docs/operations/reddit-launch-strategy.md`
- 技术博客: `docs/fullstack/webhook-debugger-blog-post.md`
