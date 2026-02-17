---
name: feishu-integration
description: 飞书 (Lark) API 集成配置和使用。Use when (1) 配置飞书机器人, (2) 发送飞书消息通知, (3) 管理飞书多维表格, (4) 配置飞书工作流, (5) 集成飞书与业务系统。
---

# 飞书集成配置

## 概述

飞书（Lark）是一人机器人公司的核心协作和通知工具。本 skill 提供：
- 飞书机器人配置
- 消息推送（文本、卡片、富文本）
- 多维表格操作
- Webhook 集成
- 自动化通知设置

## 快速开始

### 1. 创建飞书机器人

**步骤**：

1. 打开飞书开发者后台：https://open.feishu.cn/app
2. 创建企业自建应用
3. 获取凭证：
   - App ID
   - App Secret
4. 配置权限（根据需要）：
   - `im:message` - 发送消息
   - `bitable:record` - 读写多维表格
   - `contact:user.base` - 获取用户信息

### 2. 配置环境变量

在 `.env` 文件中添加：

```bash
# 飞书配置
FEISHU_APP_ID=cli_xxxxxxxxxxxx
FEISHU_APP_SECRET=xxxxxxxxxxxxxxxxxxxx
FEISHU_WEBHOOK_URL=https://open.feishu.cn/open-apis/bot/v2/hook/xxxxxxxx
```

### 3. 发送第一条消息

```bash
# 使用脚本发送测试消息
python .claude/skills/feishu-integration/scripts/send_message.py \
  --webhook $FEISHU_WEBHOOK_URL \
  --message "一人机器人公司系统启动成功！"
```

---

## 核心功能

### 1. 消息推送

#### 文本消息

```python
{
  "msg_type": "text",
  "content": {
    "text": "业务1今日收入：¥1,500\n达成率：150%"
  }
}
```

#### 富文本消息

```python
{
  "msg_type": "post",
  "content": {
    "post": {
      "zh_cn": {
        "title": "每日业务报告",
        "content": [
          [
            {
              "tag": "text",
              "text": "Business 1 收入："
            },
            {
              "tag": "text",
              "text": "¥1,500",
              "style": ["bold"]
            }
          ],
          [
            {
              "tag": "a",
              "text": "查看详情",
              "href": "https://dashboard.example.com"
            }
          ]
        ]
      }
    }
  }
}
```

#### 卡片消息（推荐）

```python
{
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
          "content": "**Business 1 (E-commerce)**\n收入：¥1,500\n达成率：150% ✅"
        }
      },
      {
        "tag": "div",
        "text": {
          "tag": "lark_md",
          "content": "**Business 2 (Tax Agency)**\n线索：48\n达成率：96% ⚠️"
        }
      },
      {
        "tag": "action",
        "actions": [
          {
            "tag": "button",
            "text": {
              "tag": "plain_text",
              "content": "查看详情"
            },
            "url": "https://dashboard.example.com",
            "type": "primary"
          }
        ]
      }
    ]
  }
}
```

### 2. 多维表格操作

#### 创建记录

```python
# scripts/bitable_operations.py

import requests

def create_bitable_record(app_token, table_id, fields):
    """
    在多维表格中创建新记录

    Args:
        app_token: 多维表格 App Token
        table_id: 数据表 ID
        fields: 字段数据
    """
    url = f"https://open.feishu.cn/open-apis/bitable/v1/apps/{app_token}/tables/{table_id}/records"

    payload = {
        "fields": fields
    }

    response = requests.post(url, json=payload, headers=headers)
    return response.json()

# 示例：添加业务数据
fields = {
    "业务名称": "Business 1 - E-commerce",
    "日期": "2026-02-17",
    "收入": 1500,
    "目标": 1000,
    "达成率": 1.5
}

create_bitable_record(app_token, table_id, fields)
```

#### 查询记录

```python
def query_bitable_records(app_token, table_id, filter_condition=None):
    """
    查询多维表格记录

    Args:
        app_token: 多维表格 App Token
        table_id: 数据表 ID
        filter_condition: 过滤条件（可选）
    """
    url = f"https://open.feishu.cn/open-apis/bitable/v1/apps/{app_token}/tables/{table_id}/records/search"

    payload = {
        "view_id": "viwxxxxxxxx",
        "field_names": ["业务名称", "日期", "收入"],
        "filter": filter_condition,
        "sort": [{"field_name": "日期", "desc": True}]
    }

    response = requests.post(url, json=payload, headers=headers)
    return response.json()
```

### 3. 自动化通知场景

#### 场景1：每日业务报告

**触发时间**: 每天 21:00

**流程**:
1. ecommerce-analyst 生成每日数据
2. project-coordinator 汇总所有业务数据
3. 发送飞书卡片消息

**配置文件**: `scripts/daily_report.py`

```python
# 每日报告自动化
def send_daily_report():
    # 1. 收集数据
    b1_data = get_business1_metrics()
    b2_data = get_business2_metrics()
    b3_data = get_business3_metrics()

    # 2. 生成卡片
    card = generate_report_card(b1_data, b2_data, b3_data)

    # 3. 发送消息
    send_feishu_card(webhook_url, card)

# 定时任务（cron: 0 21 * * *）
send_daily_report()
```

#### 场景2：异常告警

**触发条件**: 达成率 < 80% 或 API 错误

**流程**:
1. quality-monitor 检测异常
2. 立即发送飞书告警
3. @相关责任人

**配置文件**: `scripts/alert.py`

```python
# 异常告警
def send_alert(severity, message, mentioned_users=None):
    card = {
        "msg_type": "interactive",
        "card": {
            "header": {
                "title": {
                    "tag": "plain_text",
                  "content": f"🚨 {severity} 告警"
                },
                "template": "red" if severity == "HIGH" else "orange"
            },
            "elements": [
                {
                    "tag": "div",
                    "text": {
                        "tag": "lark_md",
                        "content": message
                    }
                },
                {
                    "tag": "div",
                    "text": {
                        "tag": "lark_md",
                        "content": " ".join([f"<at user_id='{uid}'>{uid}</at>" for uid in mentioned_users or []])
                    }
                }
            ]
        }
    }

    send_feishu_message(webhook_url, card)

# 示例：Business 2 达成率过低
send_alert(
    severity="HIGH",
    message="**Business 2 达成率过低**\n当前：75%\n目标：100%\n需要立即关注！",
    mentioned_users=["ou_xxxxx"]  # @项目负责人
)
```

#### 场景3：周报提醒

**触发时间**: 每周日 18:00

**流程**:
1. 提醒 project-coordinator 生成周战略
2. 提醒各业务 agent 提交周报

```python
# 周报提醒
def send_weekly_reminder():
    card = {
        "msg_type": "interactive",
        "card": {
            "header": {
                "title": {
                    "tag": "plain_text",
                    "content": "📅 周报提醒"
                },
                "template": "purple"
            },
            "elements": [
                {
                    "tag": "div",
                    "text": {
                        "tag": "lark_md",
                        "content": "**本周任务清单**\n- [ ] project-coordinator: 生成周战略\n- [ ] Business 1: 提交周报\n- [ ] Business 2: 提交周报\n- [ ] Business 3: 提交周报"
                    }
                },
                {
                    "tag": "note",
                    "elements": [
                        {
                            "tag": "plain_text",
                            "content": "截止时间：今晚 20:00"
                        }
                    ]
                }
            ]
        }
    }

    send_feishu_message(webhook_url, card)
```

---

## 与一人机器人公司集成

### 1. Agent 集成配置

在各个 agent 的配置中添加飞书通知：

#### project-coordinator
```markdown
## Daily Reporting

After generating daily strategy:
1. Use feishu-integration skill
2. Send daily report card to webhook
3. Include all 3 business metrics

Script: .claude/skills/feishu-integration/scripts/daily_report.py
```

#### quality-monitor
```markdown
## Alert Mechanism

When compliance issue detected:
1. Log issue in logs/{date}/quality-review-{timestamp}.md
2. Send HIGH severity alert via feishu-integration
3. Mention project-coordinator

Script: .claude/skills/feishu-integration/scripts/alert.py
```

### 2. Webhook 配置

创建飞书群组并配置机器人：

**步骤**：
1. 创建飞书群组："一人机器人公司-运营群"
2. 添加机器人：自定义机器人
3. 获取 Webhook URL
4. 配置安全设置（推荐：签名验证）

**Webhook URL 示例**：
```
https://open.feishu.cn/open-apis/bot/v2/hook/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
```

**签名验证**（可选）：
```python
import hmac
import hashlib
import base64
import time

def generate_signature(secret, timestamp):
    string_to_sign = f"{timestamp}\n{secret}"
    hmac_code = hmac.new(
        string_to_sign.encode("utf-8"),
        digestmod=hashlib.sha256
    ).digest()
    signature = base64.b64encode(hmac_code).decode('utf-8')
    return signature

timestamp = int(time.time())
signature = generate_signature("your_secret", timestamp)

# 在请求中添加
payload = {
    "timestamp": timestamp,
    "sign": signature,
    "msg_type": "text",
    "content": {"text": "测试消息"}
}
```

---

## 脚本说明

### 1. send_message.py
发送简单文本消息

```bash
python scripts/send_message.py \
  --webhook $FEISHU_WEBHOOK_URL \
  --message "测试消息" \
  --type text
```

### 2. send_card.py
发送卡片消息

```bash
python scripts/send_card.py \
  --webhook $FEISHU_WEBHOOK_URL \
  --template daily_report \
  --data '{"b1_revenue": 1500, "b2_leads": 48}'
```

### 3. bitable_operations.py
多维表格操作

```bash
# 创建记录
python scripts/bitable_operations.py \
  --action create \
  --app-token $FEISHU_APP_TOKEN \
  --table-id tblxxxxxx \
  --fields '{"业务名称": "Business 1", "收入": 1500}'

# 查询记录
python scripts/bitable_operations.py \
  --action query \
  --app-token $FEISHU_APP_TOKEN \
  --table-id tblxxxxxx \
  --filter '{"conjunction": "and", "conditions": [{"field_name": "日期", "operator": "is", "value": ["today"]}]}'
```

### 4. daily_report.py
发送每日报告

```bash
# 手动触发
python scripts/daily_report.py

# 定时任务（crontab）
0 21 * * * cd /Users/branco/ai-workflow && python .claude/skills/feishu-integration/scripts/daily_report.py
```

### 5. alert.py
发送告警

```bash
python scripts/alert.py \
  --severity HIGH \
  --message "Business 2 达成率过低" \
  --mention ou_xxxxx,ou_yyyyy
```

---

## 模板库

### 1. 每日报告模板

位置：`assets/templates/daily_report.json`

```json
{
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
        "fields": [
          {
            "is_short": true,
            "text": {
              "tag": "lark_md",
              "content": "**Business 1**\n收入：¥{b1_revenue}\n达成率：{b1_rate}%"
            }
          },
          {
            "is_short": true,
            "text": {
              "tag": "lark_md",
              "content": "**Business 2**\n线索：{b2_leads}\n达成率：{b2_rate}%"
            }
          }
        ]
      },
      {
        "tag": "note",
        "elements": [
          {
            "tag": "plain_text",
            "content": "📅 {date}"
          }
        ]
      }
    ]
  }
}
```

### 2. 告警模板

位置：`assets/templates/alert.json`

### 3. 周报提醒模板

位置：`assets/templates/weekly_reminder.json`

---

## 最佳实践

### ✅ 推荐做法

1. **使用卡片消息**：视觉效果好，信息结构化
2. **分级告警**：HIGH/MEDIUM/LOW，避免告警疲劳
3. **@相关人员**：重要消息及时通知
4. **定时报告**：每日、每周固定时间
5. **签名验证**：确保消息安全

### ❌ 避免做法

1. **过度通知**：每小时推送会导致被忽略
2. **纯文本消息**：信息密度低，不易阅读
3. **无告警分级**：所有告警都紧急 = 都不紧急
4. **硬编码 Webhook**：使用环境变量

---

## 参考文档

- [飞书开放平台文档](https://open.feishu.cn/document/)
- [机器人 Webhook 使用指南](references/webhook_guide.md)
- [多维表格 API 参考](references/bitable_api.md)
- [消息卡片设计规范](references/card_design.md)

---

## 故障排查

### 问题1：消息发送失败

**检查**：
1. Webhook URL 是否正确
2. 签名是否匹配（如果启用）
3. 网络连接是否正常

**调试**：
```bash
curl -X POST $FEISHU_WEBHOOK_URL \
  -H "Content-Type: application/json" \
  -d '{"msg_type":"text","content":{"text":"测试"}}'
```

### 问题2：多维表格权限错误

**检查**：
1. App 是否有 `bitable:record` 权限
2. App 是否被添加到多维表格的协作者
3. Access Token 是否过期

### 问题3：消息格式错误

**检查**：
1. JSON 格式是否正确
2. 字段名是否匹配飞书 API 规范
3. 卡片元素是否符合规范

---

## 下一步

1. [ ] 创建飞书群组并添加机器人
2. [ ] 配置环境变量
3. [ ] 测试发送第一条消息
4. [ ] 配置每日报告自动化
5. [ ] 配置告警通知
6. [ ] 集成到各 agent 工作流

---

**创建日期**: 2026-02-17
**维护者**: Claude (Sonnet 4.5)
**版本**: v1.0
