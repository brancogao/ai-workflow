---
name: n8n-automation
description: n8n 工作流自动化配置和使用。Use when (1) 创建自动化工作流, (2) 集成多个系统和服务, (3) 配置定时任务, (4) 处理 Webhook 和 API 集成, (5) 数据同步和转换。
---

# n8n 自动化配置

## 概述

n8n 是一人机器人公司的核心自动化引擎。本 skill 提供：
- 工作流设计和配置
- 定时任务管理
- Webhook 处理
- 数据转换和同步
- 与业务系统集成

## 快速开始

### 1. 安装 n8n

**方式1：npm 全局安装**

```bash
npm install n8n -g

# 启动 n8n
n8n start

# 访问：http://localhost:5678
```

**方式2：Docker**

```bash
docker run -it --rm \
  --name n8n \
  -p 5678:5678 \
  -v ~/.n8n:/home/node/.n8n \
  n8nio/n8n

# 访问：http://localhost:5678
```

**方式3：Cloud 版本**

注册 n8n.cloud（适合生产环境）

### 2. 创建第一个工作流

**场景**：每日业务报告自动化

**步骤**：
1. 打开 n8n 界面：http://localhost:5678
2. 点击 "New Workflow"
3. 添加节点：
   - Schedule Trigger（每日 21:00）
   - HTTP Request（获取业务数据）
   - Function（数据转换）
   - Webhook（发送到飞书）

### 3. 导入预定义工作流

```bash
# 导入每日报告工作流
n8n import:workflow --input=assets/workflows/daily_report.json

# 导入告警工作流
n8n import:workflow --input=assets/workflows/alert.json
```

---

## 核心功能

### 1. 定时任务（Cron Triggers）

#### 每日报告工作流

**触发器**：Schedule Trigger
**Cron 表达式**：`0 21 * * *`（每天 21:00）

**工作流配置**：

```json
{
  "nodes": [
    {
      "name": "每日触发",
      "type": "n8n-nodes-base.scheduleTrigger",
      "position": [250, 300],
      "parameters": {
        "rule": {
          "interval": [
            {
              "field": "hours",
              "hoursAt": 21
            }
          ]
        }
      }
    },
    {
      "name": "获取业务数据",
      "type": "n8n-nodes-base.function",
      "position": [450, 300],
      "parameters": {
        "functionCode": "// 调用各业务 API 获取数据\nconst b1Data = await this.helpers.httpRequest({\n  method: 'GET',\n  url: 'http://localhost:3000/api/business1/metrics',\n});\n\nconst b2Data = await this.helpers.httpRequest({\n  method: 'GET',\n  url: 'http://localhost:3000/api/business2/metrics',\n});\n\nconst b3Data = await this.helpers.httpRequest({\n  method: 'GET',\n  url: 'http://localhost:3000/api/business3/metrics',\n});\n\nreturn {\n  json: {\n    b1: JSON.parse(b1Data),\n    b2: JSON.parse(b2Data),\n    b3: JSON.parse(b3Data),\n    date: new Date().toISOString().split('T')[0]\n  }\n};"
      }
    },
    {
      "name": "发送飞书通知",
      "type": "n8n-nodes-base.httpRequest",
      "position": [650, 300],
      "parameters": {
        "url": "=$env.FEISHU_WEBHOOK_URL",
        "method": "POST",
        "bodyParameters": {
          "msg_type": "interactive",
          "card": {
            "header": {
              "title": {
                "tag": "plain_text",
                "content": "📊 每日业务报告"
              },
              "template": "blue"
            },
            "elements": [
              {
                "tag": "div",
                "text": {
                  "tag": "lark_md",
                  "content": "=**Business 1**\n收入：¥{{ $json.b1.revenue }}\n达成率：{{ $json.b1.rate }}%"
                }
              },
              {
                "tag": "div",
                "text": {
                  "tag": "lark_md",
                  "content": "=**Business 2**\n线索：{{ $json.b2.leads }}\n达成率：{{ $json.b2.rate }}%"
                }
              },
              {
                "tag": "div",
                "text": {
                  "tag": "lark_md",
                  "content": "=**Business 3**\n收入：¥{{ $json.b3.revenue }}\n达成率：{{ $json.b3.rate }}%"
                }
              }
            ]
          }
        }
      }
    }
  ],
  "connections": {
    "每日触发": {
      "main": [[{"node": "获取业务数据", "type": "main", "index": 0}]]
    },
    "获取业务数据": {
      "main": [[{"node": "发送飞书通知", "type": "main", "index": 0}]]
    }
  }
}
```

#### 周报提醒工作流

**触发器**：Schedule Trigger
**Cron 表达式**：`0 18 * * 0`（每周日 18:00）

### 2. Webhook 处理

#### 接收外部 Webhook

**场景**：GitHub Webhook 集成

```json
{
  "name": "GitHub Webhook",
  "type": "n8n-nodes-base.webhook",
  "parameters": {
    "path": "github-webhook",
    "httpMethod": "POST"
  }
}
```

**处理逻辑**：

```javascript
// 在 Function 节点中处理
const payload = items[0].json;

if (payload.action === 'opened' && payload.pull_request) {
  // 新 PR 创建
  return {
    json: {
      event: 'pr_opened',
      repo: payload.repository.name,
      pr_number: payload.pull_request.number,
      pr_title: payload.pull_request.title,
      author: payload.pull_request.user.login
    }
  };
}

return { json: { ignored: true } };
```

#### 触发外部 Webhook

**场景**：触发飞书 Webhook

```json
{
  "name": "触发飞书",
  "type": "n8n-nodes-base.httpRequest",
  "parameters": {
    "url": "{{$env.FEISHU_WEBHOOK_URL}}",
    "method": "POST",
    "bodyParameters": {
      "msg_type": "text",
      "content": {
        "text": "={{ $json.message }}"
      }
    }
  }
}
```

### 3. 数据转换和处理

#### 数据聚合

```javascript
// 从多个数据源聚合并计算
const allData = items.map(item => item.json);

const summary = {
  total_revenue: allData.reduce((sum, d) => sum + d.revenue, 0),
  total_leads: allData.reduce((sum, d) => sum + d.leads, 0),
  avg_conversion_rate: allData.reduce((sum, d) => sum + d.conversion_rate, 0) / allData.length,
  date: new Date().toISOString().split('T')[0]
};

return { json: summary };
```

#### 数据过滤

```javascript
// 过滤达成率低于目标的数据
const underperforming = items.filter(item => {
  return item.json.rate < 0.8; // 达成率 < 80%
});

return underperforming;
```

### 4. API 集成

#### 与 Claude Code API 集成

```json
{
  "name": "调用 Claude API",
  "type": "n8n-nodes-base.httpRequest",
  "parameters": {
    "url": "https://api.anthropic.com/v1/messages",
    "method": "POST",
    "headers": {
      "x-api-key": "{{$env.ANTHROPIC_API_KEY}}",
      "anthropic-version": "2023-06-01",
      "content-type": "application/json"
    },
    "bodyParameters": {
      "model": "claude-sonnet-4-5-20250929",
      "max_tokens": 1024,
      "messages": [
        {
          "role": "user",
          "content": "={{ $json.prompt }}"
        }
      ]
    }
  }
}
```

#### 与飞书 API 集成

```json
{
  "name": "获取飞书 Access Token",
  "type": "n8n-nodes-base.httpRequest",
  "parameters": {
    "url": "https://open.feishu.cn/open-apis/auth/v3/tenant_access_token/internal",
    "method": "POST",
    "bodyParameters": {
      "app_id": "{{$env.FEISHU_APP_ID}}",
      "app_secret": "{{$env.FEISHU_APP_SECRET}}"
    }
  }
}
```

---

## 一人机器人公司工作流库

### 工作流1：每日业务报告

**文件**：`assets/workflows/daily_report.json`

**功能**：
- 每天 21:00 自动运行
- 从3个业务线获取数据
- 生成报告并发送到飞书
- 记录到多维表格

**触发器**：Schedule Trigger (0 21 * * *)

**节点**：
1. Schedule Trigger
2. HTTP Request (Business 1 API)
3. HTTP Request (Business 2 API)
4. HTTP Request (Business 3 API)
5. Function (数据聚合)
6. HTTP Request (发送飞书)
7. HTTP Request (写入多维表格)

### 工作流2：异常告警

**文件**：`assets/workflows/alert.json`

**功能**：
- 监听 Webhook 触发
- 根据告警级别发送不同格式消息
- @相关人员

**触发器**：Webhook

**节点**：
1. Webhook (监听告警)
2. Function (解析告警级别)
3. Switch (根据级别分支)
4. HTTP Request (发送飞书 HIGH)
5. HTTP Request (发送飞书 MEDIUM)
6. HTTP Request (发送飞书 LOW)

### 工作流3：周报生成

**文件**：`assets/workflows/weekly_report.json`

**功能**：
- 每周日 20:00 运行
- 汇总本周数据
- 生成周报并发送

**触发器**：Schedule Trigger (0 20 * * 0)

### 工作流4：数据同步

**文件**：`assets/workflows/data_sync.json`

**功能**：
- 每小时同步业务数据到飞书多维表格
- 确保数据一致性

**触发器**：Schedule Trigger (0 * * * *)

### 工作流5：GitHub Issue 同步

**文件**：`assets/workflows/github_sync.json`

**功能**：
- 监听 GitHub Webhook
- 新 Issue 自动发送到飞书
- 创建任务追踪

**触发器**：Webhook (GitHub)

---

## 与一人机器人公司集成

### 1. Agent 集成

#### project-coordinator

**集成点**：
- 调用 n8n API 触发工作流
- 生成战略后自动启动执行流程

**配置**：
```markdown
## Strategic Planning Workflow

After generating weekly strategy:
1. Save strategy to logs/{date}/weekly-strategy-{date}.md
2. Trigger n8n workflow via HTTP POST

Endpoint: http://localhost:5678/webhook/strategy-executed
Payload:
\`\`\`json
{
  "strategy_file": "logs/2026-02-24/weekly-strategy-2026-02-24.md",
  "priority": "high",
  "businesses": ["b1", "b2", "b3"]
}
\`\`\`
```

#### task-scheduler

**集成点**：
- 任务创建后触发 n8n 同步
- 定时任务由 n8n 管理

**配置**：
```markdown
## Task Distribution

When creating task queue:
1. Update business-{X}/task-queue.md
2. Trigger n8n workflow to distribute tasks

Endpoint: http://localhost:5678/webhook/tasks-created
```

#### quality-monitor

**集成点**：
- 发现问题时触发告警工作流

**配置**：
```markdown
## Quality Alert

When critical issue found:
1. Log in logs/{date}/quality-review-{timestamp}.md
2. Trigger n8n alert workflow

Endpoint: http://localhost:5678/webhook/alert
Payload:
\`\`\`json
{
  "severity": "HIGH",
  "message": "Business 2 compliance issue",
  "source": "quality-monitor",
  "details": {...}
}
\`\`\`
```

### 2. 环境变量配置

在 `.env` 中添加：

```bash
# n8n 配置
N8N_HOST=localhost
N8N_PORT=5678
N8N_PROTOCOL=http
N8N_API_KEY=your_api_key_here

# Webhook URLs
N8N_WEBHOOK_URL=http://localhost:5678/webhook
N8N_STRATEGY_WEBHOOK=http://localhost:5678/webhook/strategy-executed
N8N_ALERT_WEBHOOK=http://localhost:5678/webhook/alert
N8N_TASK_WEBHOOK=http://localhost:5678/webhook/tasks-created
```

### 3. API 调用示例

#### 触发工作流

```bash
# 触发每日报告工作流
curl -X POST http://localhost:5678/webhook/daily-report \
  -H "Content-Type: application/json" \
  -d '{
    "trigger": "manual",
    "source": "project-coordinator"
  }'

# 触发告警工作流
curl -X POST http://localhost:5678/webhook/alert \
  -H "Content-Type: application/json" \
  -d '{
    "severity": "HIGH",
    "message": "Business 2 达成率过低",
    "mentioned_users": ["ou_xxxxx"]
  }'
```

#### 查询工作流状态

```bash
# 获取所有工作流
curl -X GET http://localhost:5678/api/v1/workflows \
  -H "X-N8N-API-KEY: $N8N_API_KEY"

# 获取特定工作流执行历史
curl -X GET http://localhost:5678/api/v1/executions?workflowId=1 \
  -H "X-N8N-API-KEY: $N8N_API_KEY"
```

---

## 脚本说明

### 1. trigger_workflow.py

触发 n8n 工作流

```bash
python scripts/trigger_workflow.py \
  --webhook daily-report \
  --payload '{"manual": true}'
```

### 2. monitor_workflows.py

监控工作流执行状态

```bash
python scripts/monitor_workflows.py \
  --api-key $N8N_API_KEY \
  --check-failed
```

### 3. export_workflow.py

导出工作流为 JSON

```bash
python scripts/export_workflow.py \
  --workflow-id 1 \
  --output assets/workflows/my_workflow.json
```

---

## 最佳实践

### 1. 工作流设计原则

✅ **推荐**：
- 单一职责：每个工作流做一件事
- 模块化：使用子工作流复用逻辑
- 错误处理：添加 Error Trigger 节点
- 文档化：为每个节点添加注释

❌ **避免**：
- 过于复杂的工作流（节点 > 20 个）
- 硬编码凭证（使用环境变量）
- 无限循环（小心触发器嵌套）

### 2. 性能优化

- 使用批量处理（Batch 节点）
- 缓存重复请求结果
- 避免不必要的 API 调用
- 设置合理的超时时间

### 3. 安全考虑

- 使用环境变量存储敏感信息
- 启用 Webhook 签名验证
- 限制 Webhook 访问（IP 白名单）
- 定期轮换 API Key

---

## 常见场景

### 场景1：跨系统数据同步

**需求**：将业务数据同步到飞书多维表格

**工作流**：
1. Schedule Trigger（每小时）
2. HTTP Request（获取业务数据）
3. Function（数据转换）
4. HTTP Request（写入飞书多维表格）
5. Error Trigger（错误处理）

### 场景2：多条件告警

**需求**：根据不同条件发送不同级别告警

**工作流**：
1. Webhook（接收告警）
2. Function（分析条件）
3. Switch（根据级别分支）
4. HTTP Request（发送 HIGH 告警）
5. HTTP Request（发送 MEDIUM 告警）
6. HTTP Request（发送 LOW 告警）

### 场景3：定时报告

**需求**：每天生成报告并发送

**工作流**：
1. Schedule Trigger（每天 21:00）
2. HTTP Request × 3（获取3个业务数据）
3. Function（汇总计算）
4. HTTP Request（发送飞书）
5. HTTP Request（写入数据库）

---

## 故障排查

### 问题1：工作流执行失败

**检查**：
1. 查看执行日志
2. 检查节点配置
3. 验证 API 凭证
4. 测试单独节点

**调试**：
```bash
# 查看执行日志
curl -X GET http://localhost:5678/api/v1/executions/{executionId} \
  -H "X-N8N-API-KEY: $N8N_API_KEY"
```

### 问题2：Webhook 未触发

**检查**：
1. Webhook URL 是否正确
2. n8n 是否在运行
3. 网络连接是否正常
4. Webhook 节点是否激活

### 问题3：定时任务未执行

**检查**：
1. Cron 表达式是否正确
2. n8n 是否在运行
3. 时区设置是否正确
4. 工作流是否激活

---

## 监控和日志

### 1. 执行历史

n8n 自动记录所有工作流执行历史：
- 成功/失败状态
- 执行时间
- 输入/输出数据
- 错误信息

访问：http://localhost:5678/executions

### 2. 日志查看

```bash
# 查看 n8n 日志
docker logs n8n

# 或（如果是 npm 安装）
# 日志位置：~/.n8n/logs/
tail -f ~/.n8n/logs/n8n.log
```

### 3. 告警集成

配置工作流失败时发送飞书告警：

```json
{
  "name": "Error Trigger",
  "type": "n8n-nodes-base.errorTrigger",
  "parameters": {},
  "connections": {
    "main": [[{
      "node": "发送告警",
      "type": "main",
      "index": 0
    }]]
  }
}
```

---

## 参考文档

- [n8n 官方文档](https://docs.n8n.io/)
- [节点参考](https://docs.n8n.io/integrations/)
- [工作流模板库](references/workflow_templates.md)
- [常见问题](references/faq.md)

---

## 下一步

1. [ ] 安装并启动 n8n
2. [ ] 导入预定义工作流
3. [ ] 配置环境变量
4. [ ] 测试工作流
5. [ ] 集成到 agent 工作流
6. [ ] 设置监控和告警

---

**创建日期**: 2026-02-17
**维护者**: Claude (Sonnet 4.5)
**版本**: v1.0
