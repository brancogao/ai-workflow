# Webhook Debugger PRD v1

> Product Lead: Don Norman 思维模型
> Date: 2026-02-17
> Status: MVP Definition

---

## 一、产品愿景

### 一句话描述

**"Webhook.site + 90 天 Time Machine"**

开发者调试第三方 webhook 时最痛苦的不是「知道失败了」，而是「搞清楚为什么失败」和「追溯历史问题」。我们提供捕获、存储、重放三件套，让 webhook 调试从小时级变成分钟级。

### 目标用户画像

**Primary Persona: 独立开发者 Alex**

```
背景:
- 独立开发者 / 小团队后端工程师
- 每周处理 2-5 个第三方集成（Stripe、GitHub、Shopify、Slack）
- 每天收到 50-500 个 webhook 调用

痛点:
- GitHub webhook 日志只保留 3 天，想追溯上周的问题时已经没了
- Stripe webhook 失败，dashboard 只显示 "Failed"，不知道具体原因
- 调试需要反复在平台里点 "Redeliver"，效率极低
- 本地调试需要 ngrok，每次重启 URL 就变了

期望:
- 一个 URL 就能收所有 webhook，不用配置
- 能看到完整的 headers、body、timestamp
- 能一键把任意历史 webhook 重发到本地
- 不用担心日志过期

付费意愿:
- 愿意付 $9/月 省下每周 2 小时的调试时间
- 不愿意付 $39/月 买 Hookdeck（功能太多，用不上）
```

**Secondary Persona: 小团队技术负责人 Sam**

```
背景:
- 5-20 人 SaaS 公司的技术负责人
- 团队有 3-5 个 webhook 集成需要维护

痛点:
- 团队成员都在调试 webhook，没有统一的地方看日志
- 新人入职要配置 ngrok，很折腾
- 想共享调试环境给前端同事

期望:
- 团队共享一个调试空间
- 能看到谁在调试什么
- API 访问，方便 CI/CD 集成

付费意愿:
- 愿意付 $29/月 为团队买效率
```

---

## 二、核心用户场景

### 场景 1: 追溯历史问题（最核心场景）

```
背景: Alex 收到客户邮件，说上周五的一个订单没到账
问题: Stripe webhook 可能失败了，但已经过了 3 天，Stripe dashboard 的日志已经没了

Without Webhook Debugger:
1. 去 Stripe dashboard 看日志 → 已经过期
2. 问客户具体时间 → 客户记不清
3. 翻自己服务器的日志 → 没有记录完整 payload
4. 放弃，告诉客户 "无法追溯"

With Webhook Debugger:
1. 登录 Webhook Debugger
2. 搜索客户邮箱或订单号
3. 找到 7 天前的 webhook 记录，完整 payload + headers
4. 一键重放到本地，复现问题
5. 修复代码，手动触发补单
```

**设计启示**:
- 搜索必须强大（支持 payload 内容搜索）
- 历史记录必须保留足够久（90 天是差异化核心）
- 重放必须简单（一键，不是三键）

### 场景 2: 本地调试 webhook 处理代码

```
背景: Alex 正在开发 Stripe webhook 处理逻辑
问题: 每次测试都需要去 Stripe dashboard 点 "Send test webhook"

Without Webhook Debugger:
1. 写完代码
2. 去 Stripe dashboard
3. 选择事件类型，点 "Send test webhook"
4. 看结果，改代码
5. 重复 2-4，每次 30 秒

With Webhook Debugger:
1. 第一次：收一个真实的 Stripe webhook 到调试器
2. 后续：点 "Replay to localhost"，直接发到本地
3. 改代码 → 点 Replay → 看结果，循环
4. 每次循环 5 秒
```

**设计启示**:
- Replay 必须支持自定义目标 URL
- Replay 按钮要在最显眼的位置
- Replay 要保持原始 headers（包括签名）

### 场景 3: 验证 webhook 签名

```
背景: Alex 不确定自己的签名验证代码对不对
问题: Stripe 的签名算法文档看不懂，想知道真实的请求长什么样

Without Webhook Debugger:
1. 看文档，写代码
2. 触发一个 webhook
3. 如果验证失败，不知道是算法问题还是 key 问题

With Webhook Debugger:
1. 在调试器里收一个 Stripe webhook
2. 看 "Headers" 标签，找到 Stripe-Signature
3. 调试器自动解析签名，显示验证结果
4. 复制 payload + signature 到本地测试
```

**设计启示**:
- Headers 展示要清晰
- 主流平台的签名验证要有智能解析
- 一键复制完整请求

### 场景 4: 团队协作调试

```
背景: Sam 的团队里，前端和后端需要同时调试同一个 webhook
问题: 前端看不到完整 payload，后端不想每次都截图分享

Without Webhook Debugger:
- 后端截图 payload 发给前端
- 前端问 "这个字段是什么意思"
- 沟通成本高

With Webhook Debugger:
- 生成一个只读分享链接
- 前端打开链接就能看完整请求
- 都不用注册
```

**设计启示**:
- 分享功能要简单（生成链接，不用注册）
- 只读分享，安全

### 场景 5: 理解失败原因（P1 功能）

```
背景: webhook 调用失败了，但不知道为什么
问题: HTTP 400 可能是超时、格式错误、签名不匹配...

Without Webhook Debugger:
- 看自己的服务器日志，猜原因

With Webhook Debugger:
- 调试器自动分析失败原因
- 显示 "可能原因：签名不匹配" 或 "目标服务器返回 500"
```

**设计启示**:
- 智能分析不是必须的，但能提升体验
- 第一版可以简单提示

---

## 三、功能规格

### P0 功能（MVP 必须有）

| 功能 | 描述 | 验收标准 |
|------|------|----------|
| **Unique URL** | 用户注册后立即获得一个唯一 URL | URL 格式: `https://whdbg.io/hook/{uuid}`，注册即生成 |
| **Payload 捕获** | 完整捕获 headers + body + timestamp | 支持 JSON、form-data、raw text；最大 1MB |
| **列表展示** | 按时间倒序展示所有收到的 webhook | 分页加载，每页 50 条；显示时间、来源、HTTP 状态 |
| **详情查看** | 点击任意 webhook 查看完整内容 | Headers、Body、Query Params 分标签展示 |
| **历史存储** | 保存 90 天（Pro 付费功能） | Free: 7 天；Pro: 90 天 |
| **一键重放** | 重放任意历史 webhook 到指定 URL | 支持输入目标 URL；保持原始 headers |
| **搜索** | 按内容搜索历史 webhook | 支持搜索 body 内容；响应时间 < 1s |
| **用户注册/登录** | GitHub OAuth 登录 | 一键登录，无需额外信息 |

### P1 功能（第一版应该有）

| 功能 | 描述 | 验收标准 |
|------|------|----------|
| **多端点** | 支持创建多个调试端点 | Pro: 10 个；Free: 1 个 |
| **签名验证** | 自动验证主流平台签名 | 支持 Stripe、GitHub、Shopify、Slack |
| **端点命名** | 给端点起名字，方便区分 | 如 "Stripe 生产"、"GitHub 测试" |
| **过滤器** | 按来源、状态码过滤 | 支持多条件组合 |
| **分享链接** | 生成只读分享链接 | 24 小时有效；无需登录查看 |
| **失败分析** | 智能提示失败可能原因 | 基于状态码和响应体的简单分析 |

### P2 功能（后续迭代）

| 功能 | 描述 | 优先级理由 |
|------|------|------------|
| **团队协作** | 多用户共享端点 | Team 档的核心功能，但 MVP 不急 |
| **API 访问** | REST API 访问 webhook 数据 | 对早期用户非必需 |
| **Webhook 转发** | 自动转发到多个目标 | 可能涉及重试逻辑，偏离「调试」定位 |
| **Slack 通知** | 新 webhook 到达时通知 | 不是调试的核心需求 |
| **自定义响应** | 配置返回的 HTTP 状态码 | 边缘场景 |
| **批量导出** | 导出 webhook 数据为 JSON/CSV | 可能用于审计，但非核心 |

---

## 四、用户流程

### 4.1 首次使用流程

```
用户首次访问
    │
    ▼
[GitHub 登录按钮]
    │
    ▼
GitHub OAuth 授权
    │
    ▼
自动创建账户 + 生成第一个端点
    │
    ▼
显示 Unique URL (大字高亮)
    │
    ├── [Copy 按钮] → 一键复制
    │
    └── [示例: 如何配置到 Stripe] → 展开文档
    │
    ▼
等待接收 webhook...
    │
    ▼
收到第一个 webhook
    │
    ▼
显示 Toast: "收到第一个 webhook!"
    │
    ▼
展示 webhook 详情
```

**设计原则**:
- 从登录到获得 URL < 10 秒
- 不需要任何配置就能开始用
- 第一个 webhook 到达时要有庆祝感

### 4.2 核心调试流程

```
[Webhook 列表页]
    │
    ├── 搜索框 (顶部，显眼)
    │
    ├── 过滤器 (来源、状态码)
    │
    └── Webhook 列表
            │
            ▼
        点击任意条目
            │
            ▼
        [详情面板 - 右侧/模态]
            │
            ├── Headers 标签
            ├── Body 标签 (默认展开)
            └── 重放控制
                    │
                    ├── 目标 URL 输入
                    │       │
                    │       ├── 保存的 URL (本地开发地址)
                    │       └── 手动输入
                    │
                    └── [Replay] 按钮 (大，显眼)
                            │
                            ▼
                        显示重放结果
                        (成功/失败 + 响应)
```

### 4.3 页面结构

```
┌─────────────────────────────────────────────────────────┐
│  Logo    端点选择器 ▼     搜索框           用户头像 ▼   │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌─────────────────────────────────────────────────┐   │
│  │  GET https://whdbg.io/hook/abc123               │   │
│  │  [Copy]  [New Endpoint]                         │   │
│  └─────────────────────────────────────────────────┘   │
│                                                         │
│  Filters: [All Sources ▼] [All Status ▼]  [Clear]     │
│                                                         │
│  ┌──────────────┬────────────────────────────────────┐ │
│  │              │                                    │ │
│  │  Webhook     │      Webhook Detail               │ │
│  │  List        │                                    │ │
│  │              │      ┌──────────────────────────┐  │ │
│  │  ● 2m ago    │      │ Headers │ Body │ Info  │  │ │
│  │  POST /hook  │      └──────────────────────────┘  │ │
│  │  Stripe      │                                    │ │
│  │  200 OK      │      {                            │ │
│  │              │        "id": "evt_123",           │ │
│  │  ○ 15m ago   │        "type": "payment_intent",  │ │
│  │  POST /hook  │        ...                        │ │
│  │  GitHub      │      }                            │ │
│  │  200 OK      │                                    │ │
│  │              │      ┌─────────────────────────┐   │ │
│  │  ○ 1h ago    │      │ Replay to:              │   │ │
│  │  ...         │      │ [http://localhost:3000] │   │ │
│  │              │      │ [🔄 Replay]             │   │ │
│  │              │      └─────────────────────────┘   │ │
│  └──────────────┴────────────────────────────────────┘ │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## 五、技术约束

### 5.1 技术栈

| 层级 | 技术选型 | 理由 |
|------|----------|------|
| **Edge Runtime** | Cloudflare Workers | 全球低延迟、免费额度大、与 D1 原生集成 |
| **数据库** | Cloudflare D1 | SQLite 兼容、与 Workers 无缝集成、成本低 |
| **前端** | React + Vite + Tailwind | 快速开发、Tailwind 适合工具类 UI |
| **认证** | GitHub OAuth | 开发者友好、无需密码管理 |
| **存储** | D1（结构化）+ R2（大 payload）| 大于 1MB 的 payload 存 R2 |

### 5.2 数据模型

```sql
-- 用户表
CREATE TABLE users (
    id TEXT PRIMARY KEY,
    github_id INTEGER UNIQUE,
    email TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    plan TEXT DEFAULT 'free'  -- free, pro, team
);

-- 端点表
CREATE TABLE endpoints (
    id TEXT PRIMARY KEY,
    user_id TEXT REFERENCES users(id),
    name TEXT,
    path TEXT UNIQUE,  -- /hook/{uuid}
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Webhook 记录表
CREATE TABLE webhooks (
    id TEXT PRIMARY KEY,
    endpoint_id TEXT REFERENCES endpoints(id),
    method TEXT,
    headers TEXT,  -- JSON
    body TEXT,     -- 如果太大，存 R2 key
    query_params TEXT,  -- JSON
    source TEXT,   -- 自动检测来源 (stripe, github, etc.)
    status_code INTEGER,  -- 重放时的响应状态
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 索引
CREATE INDEX idx_webhooks_endpoint ON webhooks(endpoint_id, created_at DESC);
CREATE INDEX idx_webhooks_body ON webhooks(body);  -- 全文搜索
```

### 5.3 边界与限制

| 限制 | Free | Pro | Team |
|------|------|-----|------|
| 端点数量 | 1 | 10 | 无限 |
| 历史保留 | 7 天 | 90 天 | 90 天 |
| 每日捕获 | 50 | 无限 | 无限 |
| Payload 大小 | 1MB | 1MB | 10MB |
| 搜索 | 支持 | 支持 | 支持 |

---

## 六、成功指标

### 6.1 北极星指标

**每周活跃调试会话数** (Weekly Active Debug Sessions)

定义：每周至少查看 1 个 webhook 详情或执行 1 次重放的用户数

为什么选这个：
- 不是注册数（可能注册后不用）
- 不是 webhook 接收数（可能是被动接收）
- 而是「真正在用产品调试」的用户数

### 6.2 漏斗指标

```
访问 Landing Page
    │
    ▼ 20% 目标
注册登录
    │
    ▼ 80% 目标
收到第一个 webhook
    │
    ▼ 50% 目标
执行第一次 Replay
    │
    ▼ 10% 目标（核心）
转化为付费用户
```

### 6.3 第一月目标

| 指标 | 目标 | 测量方法 |
|------|------|----------|
| 注册用户 | 100 | 数据库计数 |
| 收到 webhook 的用户 | 50 (50%) | 数据库计数 |
| 执行过 Replay 的用户 | 25 (25%) | 行为日志 |
| 付费用户 | 10 (10%) | Stripe 数据 |
| MRR | $90 | Stripe 数据 |

### 6.4 质量指标

| 指标 | 目标 | 测量方法 |
|------|------|----------|
| Webhook 捕获成功率 | > 99.9% | 监控日志 |
| 页面加载时间 | < 1s | Lighthouse |
| 搜索响应时间 | < 500ms | APM |
| P99 API 延迟 | < 200ms | APM |

---

## 七、不做的事情（明确边界）

### 7.1 第一版不做

| 功能 | 为什么不做 |
|------|------------|
| **Webhook 重试** | 偏离「调试」定位，进入「监控」赛道，竞争激烈 |
| **实时告警** | 监控功能，调试工具不需要 |
| **Webhook 转发规则** | 复杂度高，早期用户需求不明确 |
| **Slack/Teams 集成** | 非 core workflow |
| **团队权限管理** | Team 档暂缓，先验证 Pro 档 |
| **自定义域名** | 技术复杂，早期用户不在意 |
| **Webhook 发送** | 聚焦「接收」，发送是另一个产品 |

### 7.2 永远不做

| 功能 | 为什么永远不做 |
|------|----------------|
| **Webhook 重试服务** | 这是 Hookdeck/Svix 的地盘 |
| **Webhook 网关** | 基础设施定位，不是调试工具 |
| **低代码集成** | 偏离开发者工具定位 |
| **企业级功能** | SSO、审计日志等，不适合 Micro SaaS |

### 7.3 边界原则

```
调试工具 ✓        监控/基础设施 ✗
    │                    │
    ├── 捕获 webhook     ├── 自动重试
    ├── 查看历史         ├── 告警通知
    ├── 手动重放         ├── SLA 保证
    ├── 团队共享         ├── 高可用架构
    └── 智能分析         └── 企业支持
```

---

## 八、风险与缓解

| 风险 | 可能性 | 影响 | 缓解措施 |
|------|--------|------|----------|
| Webhook.site 升级填补空白 | 中 | 高 | 快速发布，抢占心智 |
| 开发者不愿为调试付费 | 中 | 高 | 30 天验证期，$9 低价降低决策门槛 |
| GitHub/Stripe 扩展日志保留 | 低 | 高 | 90 天 vs 3 天差距太大，不太可能追 |
| 大 payload 导致成本失控 | 低 | 中 | 限制 1MB，超标存 R2 |
| 搜索性能下降 | 中 | 中 | D1 全文搜索有限，考虑迁移到外部搜索引擎 |

---

## 九、开放问题

| 问题 | 需要谁 | 决策时间 |
|------|--------|----------|
| 产品名称最终定什么？ | marketing-godin | MVP 发布前 |
| 是否需要邮箱登录（除 GitHub 外）？ | product-norman | 第一批用户反馈后 |
| 搜索是否需要正则支持？ | interaction-cooper | 第一批用户反馈后 |
| Team 档何时推出？ | ceo-bezos | Pro 档验证成功后 |

---

## 十、时间线

| 阶段 | 时间 | 产出 |
|------|------|------|
| **设计** | Week 1 | UI 设计稿、交互流程图 |
| **MVP 开发** | Week 2-3 | 可运行的产品 |
| **内测** | Week 3 | 5-10 个 early adopter 反馈 |
| **发布** | Week 4 | Product Hunt 发布 |

---

## 附录：竞品对比

| 维度 | 我们 | Webhook.site | ngrok |
|------|------|--------------|-------|
| **定位** | 调试 + 历史追溯 | 临时调试 | 隧道 + 调试 |
| **历史保留** | 90 天 | 7 天（付费） | 无 |
| **定价** | $9/月 | 按需付费 | $8/月 |
| **重放** | 有 | 有 | 无 |
| **搜索** | 有 | 无 | 无 |
| **团队协作** | 有（Team） | 无 | 无 |
| **学习成本** | 低（注册即用） | 低 | 中（需要理解隧道） |

---

*PRD v1 by product-norman*
*"Good design is about understanding people, not features."*
