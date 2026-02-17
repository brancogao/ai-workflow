# n8n-skills 安装报告

**日期**: 2026-02-17
**来源**: https://github.com/czlonkowski/n8n-skills
**状态**: ✅ 安装成功
**执行者**: Claude (Sonnet 4.5)

---

## 📊 执行摘要

成功从 GitHub 仓库安装了 7 个 n8n 专用 Claude Code skills。

✅ **安装方式**: 手动安装（克隆 + 复制）
✅ **Skills 数量**: 7 个
✅ **识别状态**: 已被 Claude Code 识别
✅ **可用性**: 立即可用

---

## 📦 已安装的 Skills

### 1. n8n-expression-syntax
**功能**: 验证 n8n 表达式语法和修复常见错误

**激活条件**:
- 编写 n8n 表达式
- 使用 {{}} 语法
- 访问 $json/$node 变量
- 排查表达式错误
- 在工作流中处理 webhook 数据

**核心特性**:
- 核心变量 ($json, $node, $now, $env)
- **关键要点**: Webhook 数据在 `$json.body` 下
- 常见错误目录及修复方案
- 何时不使用表达式（Code 节点）

---

### 2. n8n-mcp-tools-expert (最高优先级)
**功能**: n8n-mcp MCP 工具的专家指南

**激活条件**:
- 搜索节点
- 验证配置
- 访问模板
- 管理工作流
- 使用任何 n8n-mcp 工具

**核心特性**:
- 工具选择指南（哪个工具用于哪个任务）
- nodeType 格式差异 (nodes-base.* vs n8n-nodes-base.*)
- 验证配置文件（minimal/runtime/ai-friendly/strict）
- 智能参数（IF 节点的 branch="true"）
- 自动清理系统说明

**最重要**: 教授正确的 MCP 工具使用模式和参数格式

---

### 3. n8n-workflow-patterns
**功能**: 使用 5 种经过验证的架构模式构建工作流

**激活条件**:
- 创建工作流
- 连接节点
- 设计自动化
- 规划工作流架构

**核心特性**:
- 5 种验证模式（webhook 处理、HTTP API、数据库、AI、定时任务）
- 工作流创建清单
- 来自 2,653+ n8n 模板的真实示例
- 连接最佳实践
- 模式选择指南

---

### 4. n8n-validation-expert
**功能**: 解释验证错误并指导修复

**激活条件**:
- 验证失败
- 调试工作流错误
- 处理假阳性

**核心特性**:
- 验证循环工作流
- 真实错误目录
- 自动清理行为说明
- 假阳性指南
- 不同阶段的配置文件选择

---

### 5. n8n-node-configuration
**功能**: 操作感知的节点配置指导

**激活条件**:
- 配置节点
- 理解属性依赖
- 确定 必需字段
- 选择 get_node 详细级别
- 学习节点类型的常见配置模式

**核心特性**:
- 属性依赖规则（如 sendBody → contentType）
- 操作特定要求
- AI 连接类型（AI Agent 工作流的 8 种类型）
- 常见配置模式

---

### 6. n8n-code-javascript
**功能**: 在 n8n Code 节点中编写有效的 JavaScript 代码

**激活条件**:
- 在 Code 节点中编写 JavaScript
- 排查 Code 节点错误
- 使用 $helpers 发起 HTTP 请求
- 使用 DateTime 处理日期

**核心特性**:
- 数据访问模式 ($input.all(), $input.first(), $input.item)
- **关键要点**: Webhook 数据在 `$json.body` 下
- 正确的返回格式: `[{json: {...}}]`
- 内置函数 ($helpers.httpRequest(), DateTime, $jmespath())
- 覆盖 62%+ 失败的前 5 大错误模式
- 10 个生产测试模式

---

### 7. n8n-code-python
**功能**: 在 n8n Code 节点中编写 Python 代码（了解限制）

**激活条件**:
- 在 Code 节点中编写 Python
- 了解 Python 限制
- 使用标准库

**核心特性**:
- **重要**: 95% 的用例应使用 JavaScript
- Python 数据访问 (_input, _json, _node)
- **关键限制**: 无外部库（requests, pandas, numpy）
- 标准库参考（json, datetime, re 等）
- 缺失库的替代方案
- n8n 的常见 Python 模式

---

## 🎯 Skills 优先级

根据 README，skills 的推荐使用优先级：

1. **n8n-mcp-tools-expert** (最高优先级)
   - 正确使用 MCP 工具的基础

2. **n8n-expression-syntax**
   - 避免常见语法错误

3. **n8n-workflow-patterns**
   - 学习经过验证的架构

4. **n8n-validation-expert**
   - 快速解决验证问题

5. **n8n-node-configuration**
   - 正确配置节点

6. **n8n-code-javascript**
   - Code 节点的最佳实践

7. **n8n-code-python**
   - Python 限制和替代方案

---

## 🚀 使用方式

Skills 会**自动激活**当检测到相关查询时：

### 示例触发

| 用户查询 | 激活的 Skill |
|---------|-------------|
| "如何编写 n8n 表达式？" | n8n-expression-syntax |
| "查找一个 Slack 节点" | n8n-mcp-tools-expert |
| "构建一个 webhook 工作流" | n8n-workflow-patterns |
| "为什么验证失败？" | n8n-validation-expert |
| "如何配置 HTTP Request 节点？" | n8n-node-configuration |
| "如何在 Code 节点中访问 webhook 数据？" | n8n-code-javascript |
| "可以在 Python Code 节点中使用 pandas 吗？" | n8n-code-python |

---

## 📋 与现有 Skills 的关系

### 已有的 n8n Skills

1. **n8n-automation** (之前安装)
   - 通用 n8n 自动化配置
   - 飞书集成示例
   - 工作流模板

### 新安装的 n8n Skills (7个)

这些 skills 是**互补的**：
- **n8n-automation**: 整体配置和集成指南
- **7 个新 skills**: 深入的技术细节和最佳实践

**协作关系**:
- 使用 `n8n-automation` 了解整体架构
- 使用 `n8n-mcp-tools-expert` 学习工具使用
- 使用 `n8n-expression-syntax` 避免语法错误
- 使用 `n8n-workflow-patterns` 构建工作流
- 使用其他 skills 解决具体问题

---

## ⚠️ 前提条件

### n8n-mcp MCP 服务器

这些 skills 需要与 **n8n-mcp MCP 服务器**配合使用。

**检查是否已安装**:
```bash
# 查看 .mcp.json 配置
cat .mcp.json
```

**如果未安装**:
1. 访问 https://github.com/czlonkowski/n8n-mcp
2. 按照安装指南配置 MCP 服务器
3. 更新 .mcp.json 配置

### 示例 .mcp.json

```json
{
  "mcpServers": {
    "n8n-mcp": {
      "command": "npx",
      "args": ["-y", "n8n-mcp"],
      "env": {
        "N8N_URL": "http://localhost:5678",
        "N8N_API_KEY": "your-api-key"
      }
    }
  }
}
```

---

## 📊 Skills 统计

### 安装前

- 总 skills: 10
- n8n 相关: 1 (n8n-automation)

### 安装后

- 总 skills: 17
- n8n 相关: 8
- 新增: 7 个专业 n8n skills

### Skills 覆盖

| 类别 | Skills 数量 |
|------|------------|
| n8n 工作流 | 8 |
| 飞书集成 | 1 |
| NotebookLM | 1 |
| Skills 管理 | 4 |
| 内容创作 | 4 |
| 其他 | 0 |

---

## 🎯 推荐使用场景

### 场景 1: 创建新的 n8n 工作流

**步骤**:
1. 使用 `n8n-workflow-patterns` 选择架构模式
2. 使用 `n8n-mcp-tools-expert` 搜索所需节点
3. 使用 `n8n-node-configuration` 配置节点
4. 使用 `n8n-expression-syntax` 编写表达式
5. 使用 `n8n-validation-expert` 验证和修复错误

### 场景 2: 调试现有工作流

**步骤**:
1. 使用 `n8n-validation-expert` 诊断错误
2. 使用 `n8n-expression-syntax` 检查表达式
3. 使用 `n8n-code-javascript` 或 `n8n-code-python` 修复代码节点
4. 使用 `n8n-node-configuration` 验证节点配置

### 场景 3: 学习 n8n 最佳实践

**步骤**:
1. 阅读 `n8n-mcp-tools-expert` 了解工具
2. 学习 `n8n-workflow-patterns` 中的模式
3. 参考 `n8n-node-configuration` 中的配置示例
4. 实践 `n8n-code-javascript` 中的模式

---

## ✅ 验证清单

- [x] 仓库已克隆
- [x] Skills 已复制到 .claude/skills/
- [x] 所有 SKILL.md 文件存在
- [x] Skills 已被 Claude Code 识别
- [x] 所有 7 个 skills 可用
- [ ] n8n-mcp MCP 服务器已配置（需用户确认）
- [ ] .mcp.json 配置正确（需用户确认）

---

## 📚 相关资源

### GitHub 仓库

- **n8n-skills**: https://github.com/czlonkowski/n8n-skills
- **n8n-mcp**: https://github.com/czlonkowski/n8n-mcp

### 文档

- **n8n 官方文档**: https://docs.n8n.io
- **n8n 社区**: https://community.n8n.io
- **n8n 模板**: https://n8n.io/workflows/

### 本地文档

- **n8n-automation skill**: `.claude/skills/n8n-automation/SKILL.md`
- **已安装的 7 个 skills**: `.claude/skills/n8n-*/SKILL.md`

---

## 🔄 下一步

### 立即验证

1. **检查 MCP 配置**
   ```bash
   cat .mcp.json
   ```

2. **测试 Skill 激活**
   - 尝试: "如何在 n8n 中编写表达式？"
   - 应该激活: n8n-expression-syntax

### 开始使用

1. **创建第一个工作流**
   - 使用自然语言描述需求
   - Skills 会自动激活提供帮助

2. **探索 MCP 工具**
   - 使用 n8n-mcp-tools-expert 指导
   - 搜索节点和模板

3. **学习最佳实践**
   - 阅读各个 skills 的 SKILL.md
   - 参考示例和模式

---

## 🎉 成果总结

✅ **7 个 n8n 专业 skills 已安装**
✅ **Claude Code n8n 能力大幅增强**
✅ **覆盖从表达式到工作流模式的全流程**
✅ **与现有 n8n-automation skill 完美互补**

**现在可以**:
1. 🔧 使用 MCP 工具高效构建工作流
2. ✍️ 编写正确的 n8n 表达式
3. 🏗️ 应用经过验证的工作流模式
4. 🐛 快速诊断和修复验证错误
5. ⚙️ 正确配置各种节点
6. 💻 编写高质量的 Code 节点代码
7. 🐍 了解 Python 节点的限制和替代方案

**所有 skills 已就绪，可以立即开始构建专业的 n8n 工作流！**

---

**报告生成时间**: 2026-02-17 21:20
**报告生成者**: Claude (Sonnet 4.5)
**版本**: v1.0
