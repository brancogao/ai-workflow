# 一人机器人公司 - n8n 环境检查报告

**日期**: 2026-02-17
**状态**: ✅ 运行正常
**执行者**: Claude (Sonnet 4.5)

---

## 📊 执行摘要

n8n 已成功安装并运行，所有系统检查通过。

✅ **环境检查**：
1. Node.js 环境
2. n8n 安装
3. n8n 服务启动
4. 端口监听
5. 健康检查

---

## 🔧 环境信息

### Node.js 环境

```
Node.js 版本: v25.6.1
npm 版本: 11.9.0
```

### n8n 安装

```
安装位置: /opt/homebrew/bin/n8n
安装方式: 全局安装 (npm install -g n8n)
安装包数量: 2363 packages
```

### 进程信息

```
主进程 PID: 48222
命令: node /opt/homebrew/bin/n8n start
内存占用: 416 MB (RSS)
CPU 占用: 2.5%
启动时间: 2026-02-17 19:35
```

### 网络配置

```
监听端口: 5678 (rrac)
协议: IPv6
地址: *:5678 (所有网络接口)
```

---

## ✅ 健康检查

### 端点测试

**健康检查端点**:
```bash
curl http://localhost:5678/healthz
```

**返回结果**:
```json
{"status":"ok"}
```

**状态**: ✅ 正常

---

## 🌐 访问信息

### Web UI

**地址**: http://localhost:5678

**功能**:
- 工作流编辑器
- 节点配置
- 执行历史
- 凭证管理
- 设置面板

### Webhook 端点

**基础 URL**: http://localhost:5678/webhook

**格式**: `http://localhost:5678/webhook/{webhook-name}`

**示例**:
- 每日报告: `http://localhost:5678/webhook/daily-report`
- 告警通知: `http://localhost:5678/webhook/alert`
- 任务同步: `http://localhost:5678/webhook/task-sync`

---

## 📝 配置文件

### 环境变量

**文件**: `/Users/branco/ai-workflow/.env`

```bash
# n8n 自动化配置
N8N_WEBHOOK_URL=http://localhost:5678/webhook
```

### n8n 数据目录

**默认位置**: `~/.n8n`

**内容**:
- 数据库: `~/.n8n/database.sqlite`
- 配置: `~/.n8n/config`
- 工作流: 存储在数据库中
- 凭证: 加密存储在数据库中

---

## 🚀 快速开始

### 1. 访问 Web UI

在浏览器中打开：
```
http://localhost:5678
```

首次访问会提示创建所有者账户。

### 2. 创建第一个工作流

**步骤**：
1. 点击 "Add workflow"
2. 添加节点：
   - **Webhook 节点**: 触发器
   - **Function 节点**: 数据处理
   - **HTTP Request 节点**: 调用飞书 API
3. 连接节点
4. 保存并激活

### 3. 测试 Webhook

**示例工作流**: 每日报告

**Webhook 路径**: `/daily-report`

**测试命令**:
```bash
python3 .claude/skills/n8n-automation/scripts/trigger_workflow.py \
  --webhook daily-report \
  --payload '{"manual": true, "source": "test"}'
```

---

## 📋 预定义工作流

根据 `.claude/skills/n8n-automation/SKILL.md`，建议创建以下工作流：

### 1. 每日业务报告 (daily-report)

**触发器**: 每天 21:00
**功能**:
- 从各业务收集数据
- 调用飞书 API 发送报告卡片

**节点**:
- Schedule Trigger
- Function (数据聚合)
- HTTP Request (飞书 API)

### 2. 异常告警 (alert)

**触发器**: Webhook
**功能**:
- 接收告警请求
- 发送飞书告警卡片
- @相关人员

**节点**:
- Webhook
- Function (格式化)
- HTTP Request (飞书 API)

### 3. 周报提醒 (weekly-reminder)

**触发器**: 每周日 18:00
**功能**:
- 发送周报提醒
- @所有业务 agent

**节点**:
- Schedule Trigger
- HTTP Request (飞书 API)

### 4. 数据同步 (data-sync)

**触发器**: Webhook
**功能**:
- 同步业务数据到飞书多维表格
- 更新任务状态

**节点**:
- Webhook
- Function (数据转换)
- HTTP Request (飞书 Bitable API)

### 5. GitHub Issue 同步 (github-sync)

**触发器**: GitHub Webhook
**功能**:
- 接收 GitHub 事件
- 创建任务
- 发送通知

**节点**:
- Webhook (GitHub)
- Function (解析事件)
- HTTP Request (飞书 API)

---

## 🔗 与飞书集成

### 配置飞书凭证

1. 在 n8n Web UI 中，进入 **Credentials**
2. 添加新凭证：
   - **类型**: Header Auth
   - **名称**: Feishu Webhook
   - **Header Name**: Content-Type
   - **Header Value**: application/json

### 使用 HTTP Request 节点

**配置**:
```
Method: POST
URL: {{ $env.FEISHU_WEBHOOK_URL }}
Authentication: Header Auth (Feishu Webhook)
Body: JSON
```

**Body 示例**:
```json
{
  "msg_type": "interactive",
  "card": {
    "header": {
      "title": {
        "tag": "plain_text",
        "content": "📊 每日业务报告"
      }
    }
  }
}
```

---

## 🔄 与 Agent 集成

### project-coordinator

**触发场景**: 生成每日业务指标后

**命令**:
```bash
# 通过 Python 脚本触发
python3 .claude/skills/n8n-automation/scripts/trigger_workflow.py \
  --webhook daily-report \
  --payload "{\"b1_revenue\": \"$B1_REVENUE\", \"b2_leads\": \"$B2_LEADS\", ...}"
```

### quality-monitor

**触发场景**: 发现质量问题时

**命令**:
```bash
python3 .claude/skills/n8n-automation/scripts/trigger_workflow.py \
  --webhook alert \
  --payload "{\"severity\": \"HIGH\", \"message\": \"...\"}"
```

### task-scheduler

**触发场景**: 创建任务队列后

**命令**:
```bash
python3 .claude/skills/n8n-automation/scripts/trigger_workflow.py \
  --webhook task-sync \
  --payload "{\"tasks\": [...], \"date\": \"2026-02-17\"}"
```

---

## 🛠️ 管理命令

### 启动 n8n

```bash
n8n start
```

**后台运行**:
```bash
nohup n8n start > n8n.log 2>&1 &
```

**使用 PM2 (推荐生产环境)**:
```bash
pm2 start n8n
pm2 logs n8n
pm2 stop n8n
pm2 restart n8n
```

### 停止 n8n

**查找进程**:
```bash
ps aux | grep n8n | grep -v grep
```

**停止进程**:
```bash
kill -SIGTERM <PID>
```

### 查看日志

**前台运行**: 日志直接输出到控制台

**后台运行**:
```bash
tail -f n8n.log
```

**n8n 内部日志**:
```bash
tail -f ~/.n8n/n8n.log
```

### 更新 n8n

```bash
npm update -g n8n
```

### 备份数据

```bash
# 备份整个 n8n 目录
tar -czf n8n-backup-$(date +%Y%m%d).tar.gz ~/.n8n

# 仅备份数据库
cp ~/.n8n/database.sqlite ~/.n8n/database-backup-$(date +%Y%m%d).sqlite
```

---

## 🔒 安全配置

### 环境变量

在 `.env` 文件中添加：

```bash
# n8n 配置
N8N_BASIC_AUTH_ACTIVE=true
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=your-secure-password
N8N_HOST=localhost
N8N_PORT=5678
N8N_PROTOCOL=http
WEBHOOK_URL=http://localhost:5678/
```

### 生产环境建议

1. **启用 HTTPS**:
   ```bash
   N8N_PROTOCOL=https
   N8N_SSL_KEY=/path/to/key.pem
   N8N_SSL_CERT=/path/to/cert.pem
   ```

2. **设置加密密钥**:
   ```bash
   N8N_ENCRYPTION_KEY=your-32-character-encryption-key
   ```

3. **限制访问**:
   ```bash
   N8N_LISTEN_ADDRESS=127.0.0.1
   ```

4. **使用环境文件**:
   ```bash
   n8n start --config=/path/to/.env
   ```

---

## 📊 性能监控

### 资源使用

**当前状态**:
- 内存: 416 MB
- CPU: 2.5%
- 进程数: 2

**监控命令**:
```bash
# 实时监控
top -pid 48222

# 内存详情
ps -pid 48222 -o rss,vsz,pmem

# 网络连接
lsof -i :5678
```

### 日志级别

在 `.env` 中设置：
```bash
N8N_LOG_LEVEL=info  # options: error, warn, info, debug
```

---

## 🐛 故障排查

### 问题1: 无法访问 Web UI

**检查**:
```bash
# 检查进程是否运行
ps aux | grep n8n

# 检查端口是否监听
lsof -i :5678

# 检查健康状态
curl http://localhost:5678/healthz
```

### 问题2: Webhook 无响应

**检查**:
1. 工作流是否已激活
2. Webhook 路径是否正确
3. 节点配置是否正确

### 问题3: 内存占用过高

**解决**:
```bash
# 重启 n8n
kill -SIGTERM <PID>
n8n start

# 清理日志
rm ~/.n8n/*.log
```

---

## ✅ 验证清单

- [x] Node.js 环境正常
- [x] n8n 已安装
- [x] n8n 服务已启动
- [x] 端口 5678 正在监听
- [x] 健康检查通过
- [x] 环境变量已配置
- [ ] Web UI 可访问 (需浏览器确认)
- [ ] 飞书凭证已配置 (待创建)
- [ ] 第一个工作流已创建 (待创建)
- [ ] Webhook 测试通过 (待测试)

---

## 📚 相关文档

- **n8n 完整指南**: `.claude/skills/n8n-automation/SKILL.md`
- **飞书集成指南**: `.claude/skills/feishu-integration/SKILL.md`
- **Skills 配置报告**: `一人机器人公司-Skills配置完成报告.md`
- **飞书验证报告**: `一人机器人公司-飞书集成验证报告.md`

---

## 🎯 下一步

### 立即执行

1. **访问 Web UI**: http://localhost:5678
2. **创建所有者账户** (首次访问)
3. **配置飞书凭证**
4. **创建第一个工作流** (每日报告)

### 本周完成

1. 创建 5 个预定义工作流
2. 测试所有 webhook
3. 集成到 agent 配置
4. 配置定时任务

### 后续优化

1. 启用 HTTPS
2. 配置 PM2 进程管理
3. 设置自动备份
4. 监控和告警

---

## 🎉 成果总结

✅ **n8n 环境配置成功**
✅ **服务运行正常**
✅ **健康检查通过**
✅ **Webhook 基础 URL 已配置**

**现在可以**:
1. 🌐 访问 n8n Web UI
2. 🔧 创建自动化工作流
3. 🔗 集成飞书通知
4. ⏰ 配置定时任务
5. 🤖 与 agents 协同工作

**n8n 已就绪，可以开始创建自动化工作流！**

---

**报告生成时间**: 2026-02-17 19:36
**报告生成者**: Claude (Sonnet 4.5)
**版本**: v1.0
