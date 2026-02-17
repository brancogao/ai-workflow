# Cycle #10 发布清单

## 立即行动：Hacker News 发布

### 标题
```
Show HN: Webhook Debugger – Self-hosted webhook inspector with 90-day history (Cloudflare Workers + D1)
```

### 链接
https://github.com/brancogao/webhook-debugger

### 首评（发布后立即在评论区粘贴）

```markdown
I built this after spending too many hours debugging webhook integrations. The problem is always the same: you're integrating Stripe/GitHub/Slack webhooks, something goes wrong, and by the time you check, the payload is gone or truncated in logs.

What it does:
- Gives you a unique URL to receive webhooks
- Stores everything: headers, body, query params (up to 1MB per webhook)
- Keeps 90 days of history (7 days free tier)
- Full-text search across all payloads using SQLite FTS5
- One-click replay to forward webhooks to any URL
- Auto-detects source (Stripe, GitHub, Shopify, etc.) and verifies signatures

Tech stack:
- Cloudflare Workers (edge runtime)
- D1 (SQLite at the edge)
- TypeScript
- FTS5 for search
- GitHub OAuth

Why self-hostable:
You can deploy your own instance to your Cloudflare account in about 5 minutes. Your webhook data stays in your own D1 database.

Some interesting constraints:
- No external search service - FTS5 handles everything up to 100K records
- No JWT - using HMAC-signed session tokens for simplicity
- Single Workers script - no microservices, just routing

Free tier: 1 endpoint, 7-day history
Pro: 10 endpoints, 90-day history ($9/mo)

Would love feedback from anyone who deals with webhooks regularly.

GitHub: https://github.com/brancogao/webhook-debugger
```

### 最佳发布时间
- **周二 9:00 AM PT**（太平洋时间）
- 备选：周三 9:00 AM PT

### 避免时间
- 周一、周五、周末

---

## Reddit 发布计划

### Week 1: 软启动
| Day | Subreddit | 策略 |
|-----|-----------|------|
| 周一 | r/Cloudflare | 技术分享 |
| 周三 | r/SideProject | 项目展示 |

### Week 2: 主战场
| Day | Subreddit | 策略 |
|-----|-----------|------|
| 周二 | r/selfhosted | 自部署角度 |
| 周四 | r/opensource | 开源角度 |

### Week 3: 谨慎区
| Day | Subreddit | 策略 |
|-----|-----------|------|
| 周二 | r/webdev | 问题导向 |
| 周五 | r/node | Node.js 相关 |

---

## 技术博客

已完成，位于：`docs/fullstack/webhook-debugger-blog-post.md`

**发布平台建议：**
1. Dev.to（首选 - 开发者社区）
2. Medium（次选）
3. 个人博客

---

## 成功指标

| 平台 | 及格 | 优秀 |
|------|------|------|
| HN | 前 2 页 | 前 10 |
| Reddit | 50+ upvotes | 200+ upvotes |
| 博客 | 500 阅读 | 2000+ 阅读 |
| GitHub Stars | +20 | +100 |

---

## 文档位置

- HN 内容: `docs/marketing/hn-launch-content.md`
- Reddit 策略: `docs/operations/reddit-launch-strategy.md`
- 技术博客: `docs/fullstack/webhook-debugger-blog-post.md`
