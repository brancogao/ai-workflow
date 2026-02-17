# Webhook Debugger 技术评估报告 v1

> CTO: Werner Vogels 思维模型
> Date: 2026-02-17
> Status: 技术选型结论

---

## 一、执行摘要

### 推荐方案

**Cloudflare Workers + D1（SQLite）+ R2（大 Payload 备选）**

这是经过深思熟虑后的技术选型，理由如下：

| 维度 | 结论 |
|------|------|
| **存储** | D1 是正确选择 — 我们需要结构化查询（搜索、过滤），KV 不支持 |
| **成本** | 免费额度完全够用 MVP，付费后成本结构清晰可预测 |
| **延迟** | 全球边缘部署，P99 < 100ms 可达成 |
| **开发效率** | 单一技术栈，无基础设施运维，预计 2 周 MVP |

### 核心权衡

```
D1 优势                    D1 劣势（需要接受）
─────────────────────────  ─────────────────────────
SQL 查询能力               单数据库 10GB 上限（但可多库）
强一致性                   不如 KV 的全球边缘缓存
成熟稳定                   写入有每日限制（需监控）
成本极低                   大文本搜索需要额外优化
```

**我的判断**：D1 的劣势在这个产品场景下都是可控的。90 天历史 + 搜索是核心功能，这需要 SQL，KV 根本做不到。

---

## 二、D1 vs KV 详细对比

### 2.1 功能对比

| 功能需求 | D1 (SQLite) | KV (Key-Value) | 结论 |
|----------|-------------|----------------|------|
| **存储 webhook** | INSERT 一行 = 1 row write | PUT 一个 key = 1 write | 平手 |
| **按时间范围查询** | `WHERE created_at > ?` 索引高效 | 需要手动维护时间索引 | **D1 胜** |
| **按内容搜索** | `LIKE '%keyword%'` 或 FTS | 不可能，需要遍历所有 key | **D1 胜** |
| **按来源过滤** | `WHERE source = 'stripe'` | 需要预建分类索引 | **D1 胜** |
| **分页查询** | `LIMIT 50 OFFSET 0` | 需要手动实现 cursor | **D1 胜** |
| **90 天过期清理** | `DELETE WHERE created_at < ?` | 需要逐 key 删除 | **D1 胜** |
| **单个请求延迟** | ~20-50ms（无缓存） | ~5-10ms（边缘缓存） | **KV 胜** |
| **超大 payload** | 单行 1MB 合理 | 单值 25MB | **KV 胜** |

**结论**：7/8 场景 D1 胜出。唯一 KV 优势是延迟，但 webhook 调试场景对 50ms vs 10ms 不敏感。

### 2.2 成本对比（基于 100 用户场景）

**假设**：
- 100 用户
- 每用户 500 请求/月（保守）到 5000 请求/月（活跃）
- 平均 payload 5KB
- 90 天保留，平均每条记录存储 45 天

#### 场景 A：100 用户，500 请求/月 = 50,000 请求/月

**D1 成本（Workers Paid Plan $5/月）**：

| 指标 | 用量 | 免费额度 | 超额费用 |
|------|------|----------|----------|
| Rows Written | 50,000 | 50,000,000 | $0 |
| Rows Read | 200,000（含列表、搜索） | 25,000,000,000 | $0 |
| Storage | ~225MB（50K * 5KB * 45天/90天） | 5GB | $0 |
| Workers Requests | 100,000（含重放） | 10,000,000 | $0 |
| **Total** | | | **$5/月** |

**KV 成本（Workers Paid Plan $5/月）**：

| 指标 | 用量 | 免费额度 | 超额费用 |
|------|------|----------|----------|
| Keys Written | 50,000 | 1,000,000 | $0 |
| Keys Read | 200,000 | 10,000,000 | $0 |
| Storage | ~225MB | 1GB | $0 |
| **Total** | | | **$5/月** |

**结论**：低用量时两者成本相同，都是 $5/月。

#### 场景 B：100 用户，5000 请求/月 = 500,000 请求/月

**D1 成本**：

| 指标 | 用量 | 免费额度 | 超额费用 |
|------|------|----------|----------|
| Rows Written | 500,000 | 50,000,000 | $0 |
| Rows Read | 2,000,000 | 25,000,000,000 | $0 |
| Storage | ~2.25GB | 5GB | $0 |
| Workers Requests | 1,000,000 | 10,000,000 | $0 |
| **Total** | | | **$5/月** |

**KV 成本**：

| 指标 | 用量 | 免费额度 | 超额费用 |
|------|------|----------|----------|
| Keys Written | 500,000 | 1,000,000 | $0 |
| Keys Read | 2,000,000 | 10,000,000 | $0 |
| Storage | ~2.25GB | 1GB | **$0.625** |
| **Total** | | | **$5.63/月** |

**结论**：中等用量时 D1 仍完全在免费额度内。

#### 场景 C：10,000 用户，5000 请求/月 = 50,000,000 请求/月

**D1 成本**：

| 指标 | 用量 | 免费额度 | 超额费用 |
|------|------|----------|----------|
| Rows Written | 50,000,000 | 50,000,000 | $0 |
| Rows Read | 200,000,000 | 25,000,000,000 | $0 |
| Storage | ~225GB | 5GB | **$165** |
| Workers Requests | 100,000,000 | 10,000,000 | **$27** |
| **Total** | | | **$197/月** |

**KV 成本**：

| 指标 | 用量 | 免费额度 | 超额费用 |
|------|------|----------|----------|
| Keys Written | 50,000,000 | 1,000,000 | **$245** |
| Keys Read | 200,000,000 | 10,000,000 | **$95** |
| Storage | ~225GB | 1GB | **$112** |
| **Total** | | | **$457/月** |

**结论**：高用量时 D1 成本约为 KV 的 43%。D1 的写入成本优势巨大（$1/million vs $5/million）。

### 2.3 技术决策

**选择 D1**，理由：

1. **功能必需**：搜索和过滤是核心功能，只有 SQL 能高效实现
2. **成本优势**：从 1000 用户开始，D1 成本显著低于 KV
3. **开发效率**：一套 SQL 搞定所有查询逻辑，不需要手动维护索引
4. **运维简单**：不需要考虑缓存一致性、索引同步等问题

---

## 三、架构设计

### 3.1 系统架构图

```
                                    ┌─────────────────────────────────────┐
                                    │           Cloudflare Edge           │
                                    │                                     │
   ┌─────────┐                      │   ┌─────────────────────────────┐   │
   │ Stripe  │───── POST ───────────────▶                             │   │
   ├─────────┤                      │   │     Webhook Receiver        │   │
   │ GitHub  │───── POST ───────────────▶   (Workers)                 │   │
   ├─────────┤                      │   │                             │   │
   │ Shopify │───── POST ───────────────▶  • 接收 webhook             │   │
   └─────────┘                      │   │  • 解析 source              │   │
                                    │   │  • 存储到 D1                │   │
                                    │   └──────────────┬──────────────┘   │
                                    │                  │                  │
                                    │                  ▼                  │
                                    │   ┌─────────────────────────────┐   │
                                    │   │                             │   │
                                    │   │      D1 Database            │   │
                                    │   │   (SQLite @ Edge)           │   │
                                    │   │                             │   │
                                    │   │  • users                    │   │
                                    │   │  • endpoints                │   │
                                    │   │  • webhooks (90 days)       │   │
                                    │   │                             │   │
                                    │   └─────────────────────────────┘   │
                                    │                                     │
                                    └─────────────────────────────────────┘

                                    ┌─────────────────────────────────────┐
                                    │           Cloudflare Edge           │
                                    │                                     │
   ┌─────────────┐                  │   ┌─────────────────────────────┐   │
   │             │                      │                             │   │
   │   Browser   │───── GET ───────────▶│     Dashboard SPA           │   │
   │             │                      │   (Workers + Static)        │   │
   │  (User)     │◀──── HTML/JSON ─────│                             │   │
   │             │                      │   • 列表/搜索/详情          │   │
   └─────────────┘                  │   │   • Replay 发起            │   │
           │                        │   │   • GitHub OAuth            │   │
           │                        │   └──────────────┬──────────────┘   │
           │                        │                  │                  │
           │ Replay                 │                  ▼                  │
           │                        │   ┌─────────────────────────────┐   │
           └────────────────────────────▶│     Replay Worker           │   │
                                    │   │                             │   │
                                    │   │  • 读取原始 webhook         │   │
                                    │   │  • 保持原始 headers         │   │
                                    │   │  • POST 到目标 URL          │   │
                                    │   │  • 返回响应结果             │   │
                                    │   │                             │   │
                                    │   └─────────────────────────────┘   │
                                    │                                     │
                                    └─────────────────────────────────────┘
```

### 3.2 数据模型

```sql
-- 用户表
CREATE TABLE users (
    id TEXT PRIMARY KEY,                    -- cuid2
    github_id INTEGER UNIQUE NOT NULL,      -- GitHub OAuth ID
    github_login TEXT,                      -- GitHub username
    email TEXT,                             -- 可选邮箱
    avatar_url TEXT,                        -- 头像
    plan TEXT DEFAULT 'free',               -- free | pro | team
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 端点表
CREATE TABLE endpoints (
    id TEXT PRIMARY KEY,                    -- cuid2
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name TEXT DEFAULT 'Default Endpoint',   -- 用户可命名
    path TEXT UNIQUE NOT NULL,              -- /hook/{uuid}
    is_active BOOLEAN DEFAULT TRUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Webhook 记录表（核心）
CREATE TABLE webhooks (
    id TEXT PRIMARY KEY,                    -- cuid2
    endpoint_id TEXT NOT NULL REFERENCES endpoints(id) ON DELETE CASCADE,

    -- 请求元数据
    method TEXT NOT NULL,                   -- GET | POST | PUT | DELETE
    source TEXT,                            -- 自动检测: stripe, github, shopify, slack, unknown
    source_verified BOOLEAN DEFAULT FALSE,  -- 签名验证结果

    -- 请求内容
    headers TEXT NOT NULL,                  -- JSON 格式存储
    body TEXT,                              -- 原始 body（可能为空）
    query_params TEXT,                      -- JSON 格式
    content_type TEXT,                      -- Content-Type header

    -- 重放相关
    replay_count INTEGER DEFAULT 0,
    last_replay_at DATETIME,
    last_replay_status INTEGER,             -- 上次重放的响应状态码
    last_replay_response TEXT,              -- 上次重放的响应体（截断）

    -- 时间戳
    received_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 索引设计（关键性能优化）
CREATE INDEX idx_webhooks_endpoint_time
    ON webhooks(endpoint_id, received_at DESC);

CREATE INDEX idx_webhooks_source
    ON webhooks(endpoint_id, source);

CREATE INDEX idx_users_github
    ON users(github_id);

-- 全文搜索（D1 支持 FTS5）
CREATE VIRTUAL TABLE webhooks_fts USING fts5(
    body,
    content='webhooks',
    content_rowid='rowid',
    tokenize='unicode61'
);

-- 触发器：自动同步 FTS 索引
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

### 3.3 API 设计

#### Webhook 接收端点

```
POST /hook/{endpoint_path}
GET /hook/{endpoint_path}   # 有些平台用 GET 验证
```

**处理流程**：
1. 根据 path 查找 endpoint
2. 解析 headers、body、query_params
3. 自动检测 source（基于 User-Agent 或特定 header）
4. 尝试验证签名（如果 source 是已知平台）
5. 存储到 D1
6. 返回 200 OK（始终返回 200，不暴露错误）

#### Dashboard API

```
# 用户认证
GET  /api/auth/github      # GitHub OAuth 发起
GET  /api/auth/callback    # OAuth 回调
POST /api/auth/logout      # 登出

# 端点管理
GET  /api/endpoints        # 列出用户所有端点
POST /api/endpoints        # 创建新端点（Pro: 最多 10 个）
GET  /api/endpoints/:id    # 获取端点详情
PUT  /api/endpoints/:id    # 更新端点（命名）
DELETE /api/endpoints/:id  # 删除端点

# Webhook 操作
GET  /api/webhooks         # 列表（分页，过滤）
GET  /api/webhooks/:id     # 详情
POST /api/webhooks/:id/replay  # 重放
GET  /api/webhooks/search  # 搜索
```

### 3.4 关键查询模式

```sql
-- 1. 列表查询（最常见）
SELECT id, method, source, received_at, replay_count
FROM webhooks
WHERE endpoint_id = ?
ORDER BY received_at DESC
LIMIT 50 OFFSET ?;

-- 2. 按来源过滤
SELECT id, method, source, received_at
FROM webhooks
WHERE endpoint_id = ? AND source = ?
ORDER BY received_at DESC
LIMIT 50;

-- 3. 全文搜索
SELECT w.id, w.method, w.source, w.received_at,
       highlight(webhooks_fts, 0, '<mark>', '</mark>') as snippet
FROM webhooks w
JOIN webhooks_fts fts ON w.rowid = fts.rowid
WHERE w.endpoint_id = ?
  AND webhooks_fts MATCH ?
ORDER BY w.received_at DESC
LIMIT 50;

-- 4. 90 天过期清理（Cron Job 每天执行）
DELETE FROM webhooks
WHERE received_at < datetime('now', '-90 days')
  AND endpoint_id IN (
    SELECT id FROM endpoints
    WHERE user_id IN (SELECT id FROM users WHERE plan != 'free')
  );

-- Free 用户 7 天过期
DELETE FROM webhooks
WHERE received_at < datetime('now', '-7 days')
  AND endpoint_id IN (
    SELECT id FROM endpoints
    WHERE user_id IN (SELECT id FROM users WHERE plan = 'free')
  );
```

---

## 四、成本估算汇总

### 4.1 阶段性成本预测

| 阶段 | 用户数 | 请求/月 | D1 成本 | Workers 成本 | **总成本** |
|------|--------|---------|---------|--------------|------------|
| MVP | 100 | 50,000 | $0 | $5 | **$5/月** |
| 验证期 | 500 | 250,000 | $0 | $5 | **$5/月** |
| 增长期 | 2,000 | 1,000,000 | $0 | $5 | **$5/月** |
| 规模期 | 10,000 | 5,000,000 | ~$20 | $5 | **$25/月** |
| 成熟期 | 50,000 | 25,000,000 | ~$90 | $15 | **$105/月** |

### 4.2 与收入的对比

假设 $9/月 Pro 档，10% 付费率：

| 阶段 | 用户 | 付费用户 | MRR | 基础设施成本 | 利润率 |
|------|------|----------|-----|--------------|--------|
| MVP | 100 | 10 | $90 | $5 | 94% |
| 验证期 | 500 | 50 | $450 | $5 | 99% |
| 增长期 | 2,000 | 200 | $1,800 | $5 | 99% |
| 规模期 | 10,000 | 1,000 | $9,000 | $25 | 99% |

**结论**：基础设施成本在可预见的未来都是毛毛雨。主要成本是开发时间和营销。

---

## 五、风险点与缓解措施

### 5.1 技术风险

| 风险 | 可能性 | 影响 | 缓解措施 |
|------|--------|------|----------|
| **D1 写入限制** | 低 | 高 | Free plan 100K writes/day 足够 MVP。超出前会有明显信号。升级 Paid plan 后 50M/月。 |
| **搜索性能下降** | 中 | 中 | FTS5 索引优化。如果 10K+ 用户时搜索变慢，考虑迁移到专门的搜索服务（Meilisearch/Algolia）。 |
| **大 Payload 问题** | 低 | 中 | 限制 1MB。超过 100KB 的 body 存 R2，D1 只存 R2 key。 |
| **D1 单库 10GB 限制** | 低 | 中 | 按用户分片（每 1000 用户一个 D1 database）。这是 D1 推荐的扩展模式。 |
| **OAuth 回调问题** | 低 | 中 | GitHub OAuth 简单稳定。本地开发用 wrangler dev 暴露的 tunnel。 |

### 5.2 运维风险

| 风险 | 可能性 | 影响 | 缓解措施 |
|------|--------|------|----------|
| **过期清理失败** | 低 | 中 | Cloudflare Cron Trigger 可靠性 99.9%+。添加监控告警。 |
| **数据库损坏** | 极低 | 高 | D1 自动备份。定期导出关键数据到 R2。 |
| **冷启动延迟** | 低 | 低 | Workers 冷启动 < 5ms。对 webhook 接收场景无影响。 |

### 5.3 业务风险

| 风险 | 可能性 | 影响 | 缓解措施 |
|------|--------|------|----------|
| **竞品抄袭** | 高 | 中 | 快速迭代。90 天历史是硬壁垒，竞品需要时间追赶。 |
| **付费转化低** | 中 | 高 | 定价 $9 门槛低。提供 14 天 Pro 试用。 |
| **滥用（垃圾流量）** | 低 | 中 | 每个 endpoint 有请求速率限制（100/分钟）。异常检测 + IP 黑名单。 |

---

## 六、扩展性路径

### 6.1 从 100 到 10,000 用户

**第一阶段（MVP → 1000 用户）**：
- 单 D1 database
- 单 Workers 脚本
- 无需任何架构变更

**第二阶段（1000 → 5000 用户）**：
- 监控 D1 写入量，确保 < 50M/月
- 添加 Cloudflare Analytics 做基础监控
- 可能需要为付费用户拆分到独立 database

**第三阶段（5000 → 10000 用户）**：
- 用户分片：每 2000 用户一个 D1 database
- Workers 脚本拆分：接收、API、定时任务独立
- 考虑添加 Redis（Upstash）做热点缓存

### 6.2 从 10,000 到 100,000 用户

这个阶段需要重新评估：

| 组件 | 当前方案 | 可能升级 |
|------|----------|----------|
| 数据库 | D1（多库分片） | 可能需要 PlanetScale/Neon（更大单库） |
| 搜索 | D1 FTS5 | Meilisearch Cloud / Algolia |
| 缓存 | 无 | Upstash Redis |
| 监控 | Cloudflare Analytics | Sentry + Grafana |

**但这是好问题**：100K 用户意味着 $90K+ MRR，有足够预算做架构升级。

---

## 七、开发计划

### 7.1 MVP 技术栈确认

| 层级 | 技术 | 版本 | 理由 |
|------|------|------|------|
| **Runtime** | Cloudflare Workers | - | 边缘执行，与 D1 原生集成 |
| **Database** | Cloudflare D1 | - | SQLite 兼容，成本极低 |
| **Frontend** | React + Vite | React 18, Vite 5 | 快速开发，HMR 体验好 |
| **Styling** | Tailwind CSS | v4 | 与 PRD 设计系统一致 |
| **Auth** | GitHub OAuth | - | 开发者友好，无密码 |
| **UI Components** | shadcn/ui | - | 可定制，无运行时依赖 |
| **ID 生成** | cuid2 | - | 碰撞安全，URL 友好 |

### 7.2 MVP 开发任务拆解

```
Week 1: 基础设施
├── Day 1-2: 项目初始化
│   ├── Wrangler 配置（Workers + D1）
│   ├── GitHub OAuth 集成
│   └── 数据库 Schema 部署
│
└── Day 3-5: 核心功能
    ├── Webhook 接收端点
    ├── 数据存储逻辑
    └── Source 自动检测

Week 2: 用户界面
├── Day 1-3: Dashboard
│   ├── 列表页（分页、过滤）
│   ├── 详情页（Headers、Body）
│   └── 搜索功能
│
└── Day 4-5: 重放功能
    ├── Replay API
    ├── 目标 URL 配置
    └── 响应展示
```

### 7.3 技术债务边界

**MVP 可以接受的技术债**：
- 没有完善的监控（用 Cloudflare Analytics 凑合）
- 没有自动化测试（手动测试覆盖核心路径）
- 硬编码的 Rate Limit（不需要配置化）

**MVP 不能接受的技术债**：
- 数据库没有索引（影响查询性能）
- 没有 Error Boundary（用户体验太差）
- OAuth 状态没有 CSRF 保护（安全漏洞）

---

## 八、下一步行动

### 立即行动（本周）

1. **创建 Cloudflare 项目**
   - `wrangler init webhook-debugger`
   - 配置 D1 database
   - 部署初始 Schema

2. **实现 GitHub OAuth**
   - 注册 GitHub OAuth App
   - 实现 `/api/auth/github` 和 `/api/auth/callback`
   - 测试登录流程

3. **实现 Webhook 接收**
   - `POST /hook/{path}` 端点
   - 解析并存储到 D1
   - 返回 200 OK

### 并行任务（与 ui-duarte 协作）

- ui-duarte 设计 Dashboard UI
- 同时实现后端 API
- 等设计稿完成后，快速实现前端

### 依赖项

| 依赖 | Owner | 阻塞任务 |
|------|-------|----------|
| GitHub OAuth App 注册 | devops-hightower | 用户登录 |
| 域名配置 | devops-hightower | 生产部署 |
| UI 设计稿 | ui-duarte | 前端实现 |

---

## 九、附录：关键决策记录

### ADR-001: 选择 D1 而非 KV

**背景**：需要存储 webhook 历史 90 天，支持搜索和过滤。

**决策**：使用 Cloudflare D1（SQLite）作为主存储。

**理由**：
1. 搜索功能需要 SQL LIKE 或 FTS，KV 无法实现
2. 按时间范围查询需要索引，D1 原生支持
3. 成本结构 D1 更优（写入 $1/M vs KV $5/M）
4. 运维简单，不需要手动维护索引

**后果**：
- 正面：功能完整、成本低、开发效率高
- 负面：延迟略高于 KV（50ms vs 10ms），对 webhook 调试场景不敏感

### ADR-002: 不使用外部搜索服务

**背景**：PRD 要求支持搜索 webhook 内容。

**决策**：MVP 阶段使用 D1 内置 FTS5，不引入 Algolia/Meilisearch。

**理由**：
1. FTS5 足够支撑 10K 用户规模
2. 减少一个外部依赖，降低运维复杂度
3. 成本为零（包含在 D1 内）

**后果**：
- 正面：架构简单、零额外成本
- 负面：搜索功能有限（无 faceting、无高亮定制），后续可能需要迁移

### ADR-003: 单体 Workers 脚本

**背景**：可以拆分为多个 Workers（接收、API、定时任务）。

**决策**：MVP 阶段使用单一 Workers 脚本处理所有逻辑。

**理由**：
1. 用户量 < 1000 时，单脚本足够
2. 减少服务间通信延迟
3. 部署简单，一个 `wrangler deploy` 搞定

**后果**：
- 正面：开发迭代快、调试方便
- 负面：5000+ 用户时可能需要拆分，到时再重构

---

*技术评估报告 v1 by cto-vogels*
*"Everything fails, all the time. Design for failure."*
