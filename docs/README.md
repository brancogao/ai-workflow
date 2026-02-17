# 一人机器人公司 - 专家委员会文档索引

**最后更新**: 2026-02-17
**版本**: v1.0

---

## 📋 文档导航

### 🏗️ 组织架构

| 文档 | 描述 | 路径 |
|------|------|------|
| **组织架构重构方案** | 完整的两层架构设计、职责分工、实施计划 | `一人机器人公司-组织架构重构方案.md` |
| **专家工作流程手册** | 如何调用专家、触发条件、响应时间 SLA | `docs/EXPERT-WORKFLOW.md` |
| **Agents 实施报告** | Layer 2 运营团队的 12 个 agents 配置详情 | `一人机器人公司-Agents实施完成报告.md` |
| **Agents 测试报告** | Layer 2 agents 的功能测试结果 | `一人机器人公司-Agents测试报告.md` |

---

## 👥 Layer 1: 专家委员会 (14位专家)

### 战略决策组 (3位)

#### 1. ceo-bezos (Jeff Bezos 思维模型)
- **职责**: 重大战略决策、PIVOT 决策、跨业务资源分配
- **配置文件**: （待创建）`docs/ceo/.claude/agents/ceo-bezos.md`
- **示例输出**:
  - `docs/ceo/cycle-02-priority-decision.md` - 优先级决策
  - `docs/ceo/webhook-monitor-decision.md` - 产品决策示例

#### 2. cfo-campbell (Patrick Campbell 思维模型)
- **职责**: 财务分析、单位经济学、定价策略
- **配置文件**: （待创建）`docs/cfo/.claude/agents/cfo-campbell.md`
- **示例输出**:
  - `docs/cfo/webhook-monitor-economics.md` - 财务分析示例

#### 3. critic-munger (Charlie Munger 思维模型)
- **职责**: 风险评估、Pre-Mortem 分析、反向思考
- **配置文件**: （待创建）`docs/critic/.claude/agents/critic-munger.md`
- **示例输出**:
  - `docs/critic/webhook-monitor-premortem.md` - Pre-Mortem 示例

---

### 市场与产品组 (2位)

#### 4. research-thompson (Ben Thompson 思维模型)
- **职责**: 市场研究、竞争分析、需求验证
- **配置文件**: （待创建）`docs/research/.claude/agents/research-thompson.md`
- **示例输出**:
  - `docs/research/webhook-monitor-market.md` - 市场研究示例
  - `docs/research/webhook-debugger-competitive-analysis.md` - 竞品分析

#### 5. product-norman (Don Norman 思维模型)
- **职责**: 产品设计、用户体验、需求定义
- **配置文件**: （待创建）`docs/product/.claude/agents/product-norman.md`
- **示例输出**:
  - `docs/product/webhook-debugger-prd-v1.md` - PRD 示例

---

### 技术与产品开发组 (4位)

#### 6. cto-vogels (Werner Vogels 思维模型)
- **职责**: 技术选型、架构设计、技术风险评估
- **配置文件**: （待创建）`docs/cto/.claude/agents/cto-vogels.md`
- **示例输出**:
  - `docs/cto/tech-evaluation-v1.md` - 技术评估示例

#### 7. fullstack-dhh (DHH 思维模型)
- **职责**: 技术实现、架构决策、代码质量
- **配置文件**: （待创建）`docs/fullstack/.claude/agents/fullstack-dhh.md`
- **示例输出**:
  - `docs/fullstack/webhook-debugger-adr.md` - 架构决策记录
  - `docs/fullstack/webhook-debugger-blog-post.md` - 技术博客

#### 8. devops-hightower (Kelsey Hightower 思维模型)
- **职责**: 基础设施、部署、运维
- **配置文件**: （待创建）`docs/devops/.claude/agents/devops-hightower.md`
- **示例输出**: （暂无）

#### 9. qa-specialist (质量保证专家)
- **职责**: 测试计划、质量保证、bug 追踪
- **配置文件**: ✅ `docs/qa/.claude/agents/qa-specialist.md` (已创建)
- **示例输出**: （暂无）

---

### 设计与用户体验组 (2位)

#### 10. ui-duarte (Matías Duarte 思维模型)
- **职责**: UI 设计、视觉规范、设计系统
- **配置文件**: （待创建）`docs/ui/.claude/agents/ui-duarte.md`
- **示例输出**:
  - `docs/ui/design-v1.md` - UI 设计规范

#### 11. interaction-cooper (Alan Cooper 思维模型)
- **职责**: 交互设计、用户流程、信息架构
- **配置文件**: （待创建）`docs/interaction/.claude/agents/interaction-cooper.md`
- **示例输出**: （暂无）

---

### 市场与运营组 (3位)

#### 12. marketing-godin (Seth Godin 思维模型)
- **职责**: 营销策略、内容策略、品牌定位
- **配置文件**: （待创建）`docs/marketing/.claude/agents/marketing-godin.md`
- **示例输出**:
  - `docs/marketing/hn-launch-playbook.md` - HN 发布手册
  - `docs/marketing/hn-launch-content.md` - HN 发布内容
  - `docs/marketing/launch-checklist-cycle10.md` - 发布检查清单
  - `docs/marketing/social-media-templates.md` - 社交媒体模板
  - `docs/marketing/dev-to-blog-post.md` - Dev.to 博客

#### 13. operations-pg (Paul Graham 思维模型)
- **职责**: 运营策略、增长策略、产品驱动增长
- **配置文件**: （待创建）`docs/operations/.claude/agents/operations-pg.md`
- **示例输出**:
  - `docs/operations/reddit-launch-strategy.md` - Reddit 发布策略

#### 14. sales-strategist (销售策略专家)
- **职责**: 销售策略、转化优化、定价
- **配置文件**: ✅ `docs/sales/.claude/agents/sales-strategist.md` (已创建)
- **示例输出**: （暂无）

---

## 🏢 Layer 2: 业务运营团队 (12位 Agents)

### 管理层 (1位)

#### 1. project-coordinator
- **职责**: 战略执行、资源分配、跨业务协调
- **配置文件**: ✅ `.claude/agents/project-coordinator.md` (已更新)
- **能力**: 调用 Layer 1 专家、生成战略计划、监控业务指标

---

### 协调层 (2位)

#### 2. task-scheduler
- **职责**: 任务调度、资源协调、工作流优化
- **配置文件**: ✅ `.claude/agents/task-scheduler.md`

#### 3. quality-monitor
- **职责**: 质量监控、合规检查、内容审核
- **配置文件**: ✅ `.claude/agents/quality-monitor.md` (plan 模式)

---

### 执行层 - Business 1: E-commerce (3位)

#### 4. ecommerce-content-creator
- **职责**: 视频脚本、广告文案、落地页
- **配置文件**: ✅ `business-1-ecommerce/.claude/agents/ecommerce-content-creator.md`
- **KPI**: 日产出 3-5 个内容

#### 5. ecommerce-publisher
- **职责**: 多平台适配、发布策略、状态监控
- **配置文件**: ✅ `business-1-ecommerce/.claude/agents/ecommerce-publisher.md`
- **KPI**: 覆盖 3 个平台，发布成功率 > 98%

#### 6. ecommerce-analyst
- **职责**: 数据分析、报告生成、优化建议
- **配置文件**: ✅ `business-1-ecommerce/.claude/agents/ecommerce-analyst.md`
- **KPI**: 每日报告输出

---

### 执行层 - Business 2: Tax Agency (3位)

#### 7. tax-content-creator
- **职责**: 财税知识内容、课程内容
- **配置文件**: ✅ `business-2-tax-agency/.claude/agents/tax-content-creator.md`
- **KPI**: 100% 准确率，必须包含免责声明

#### 8. tax-lead-converter
- **职责**: 粉丝互动、线索收集、客户转化
- **配置文件**: ✅ `business-2-tax-agency/.claude/agents/tax-lead-converter.md`
- **KPI**: 50+ 线索/周

#### 9. tax-course-promoter
- **职责**: 课程推广、转化优化
- **配置文件**: ✅ `business-2-tax-agency/.claude/agents/tax-course-promoter.md`
- **KPI**: 20+ 销售/月

---

### 执行层 - Business 3: IP Content (3位)

#### 10. ip-strategist
- **职责**: 选题分析、竞品研究、策略制定
- **配置文件**: ✅ `business-3-ip-content/.claude/agents/ip-strategist.md`
- **KPI**: 10 个对标账号/日

#### 11. ip-producer
- **职责**: 文案仿写、视频制作、缩略图设计
- **配置文件**: ✅ `business-3-ip-content/.claude/agents/ip-producer.md`
- **KPI**: 3-5 个内容/日

#### 12. ip-monetizer
- **职责**: 电商对接、销售分析、变现优化
- **配置文件**: ✅ `business-3-ip-content/.claude/agents/ip-monetizer.md`
- **KPI**: ¥20,000+/月

---

## 📊 业务概览

### Business 1: E-commerce (电商内容带货)
- **目标收入**: ¥10,000/月
- **平台**: 抖音、视频号、小红书
- **启动指南**: `business-1-ecommerce/启动指南.md`
- **运营文件**:
  - `business-1-ecommerce/task-queue.md`
  - `business-1-ecommerce/task-status.md`
  - `business-1-ecommerce/performance-metrics.md`
  - `business-1-ecommerce/content-calendar.md`

### Business 2: Tax Agency (财税咨询 + 课程)
- **目标线索**: 50/周
- **目标收入**: ¥10,000/月 (咨询 + 课程)
- **启动指南**: `business-2-tax-agency/启动指南.md`
- **运营文件**:
  - `business-2-tax-agency/task-queue.md`
  - `business-2-tax-agency/task-status.md`
  - `business-2-tax-agency/performance-metrics.md`
  - `business-2-tax-agency/content-calendar.md`

### Business 3: IP Content (IP 内容变现)
- **目标收入**: ¥20,000/月
- **变现方式**: 广告、赞助、电商
- **启动指南**: `business-3-ip-content/启动指南.md`
- **运营文件**:
  - `business-3-ip-content/task-queue.md`
  - `business-3-ip-content/task-status.md`
  - `business-3-ip-content/performance-metrics.md`
  - `business-3-ip-content/content-calendar.md`

---

## 🔧 技能系统

### 已安装的 Skills

#### 内容创作类
- `video-script-writer` - 视频脚本创作
- `ad-copy-generator` - 广告文案生成
- `landing-page-copywriter` - 落地页文案
- `social-repurposer` - 多平台内容适配
- `copy` - 通用文案创作

#### 分析类
- `social-media-analyzer` - 社交媒体分析
- `analytics-interpretation` - 数据解读
- `executive-dashboard-generator` - 仪表板生成

#### SEO 优化类
- `seo-optimizer` - SEO 优化
- `content-optimizer` - 内容优化

#### 研究类
- `content-research` - 内容研究
- `lead-research-assistant` - 线索研究

#### 其他
- `video-hook-generator` - 视频钩子生成
- `thumbnail-concept-generator` - 缩略图设计
- `solo-company-ops-workflow` - 一人公司运营工作流
- `stakeholders-org-design` - 组织设计

---

## 🚀 快速开始

### 1. 启动日常运营

```bash
cd /Users/branco/ai-workflow
```

然后告诉 project-coordinator:
```
project-coordinator, 请生成本周战略计划并启动所有业务的日常运营。
```

### 2. 调用专家支持

```
project-coordinator, 我需要 ceo-bezos 帮助评估是否应该启动第4条业务线。
背景：[提供详细信息]
```

### 3. 查看业务状态

```
显示所有3个业务的当前状态和关键指标。
```

---

## 📝 待办事项

### 高优先级

- [ ] 为所有14个专家创建配置文件（目前只有示例输出文档）
- [ ] 实现 webhook 自动触发机制
- [ ] 完成第一次端到端的专家调用测试
- [ ] 启动 Week 1 的实际运营

### 中优先级

- [ ] 创建更多专家输出示例
- [ ] 优化协作流程
- [ ] 建立专家知识库（缓存常用分析）

### 低优先级

- [ ] 开发实时监控仪表板
- [ ] 自动化测试脚本
- [ ] 成本优化策略

---

## 📚 学习路径

### 新手入门

1. 阅读 `一人机器人公司-组织架构重构方案.md` 了解整体架构
2. 阅读 `docs/EXPERT-WORKFLOW.md` 了解如何协作
3. 查看 1-2 个专家输出示例（如 `docs/ceo/webhook-monitor-decision.md`）
4. 启动第一个简单任务，观察 agents 如何工作

### 进阶使用

1. 尝试调用不同的专家，理解每个专家的专长
2. 设计一个完整的新产品开发流程
3. 优化业务运营，提升关键指标
4. 建立自己的专家调用模式

---

## 🆘 支持

### 遇到问题？

1. **技术问题**: 查看 `.claude/` 目录下的配置文件
2. **流程问题**: 查看 `docs/EXPERT-WORKFLOW.md`
3. **业务问题**: 查看各业务的 `启动指南.md`
4. **其他问题**: 联系人类创始人 (Branco)

---

**文档维护**: Claude (Sonnet 4.5)
**创建日期**: 2026-02-17
**下次更新**: 当有新专家、新技能或新业务添加时
