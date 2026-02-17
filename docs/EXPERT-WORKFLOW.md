# 专家委员会工作流程手册

## 📋 文档版本

- **版本**: v1.0
- **创建日期**: 2026-02-17
- **适用对象**: 所有 AI Agents 和人类操作员

---

## 🎯 文档目的

本文档定义了 **Layer 2 业务运营团队** 如何调用 **Layer 1 专家委员会** 的标准流程、触发条件、响应时间和协作机制。

---

## 🏗️ 组织架构回顾

```
┌─────────────────────────────────────────┐
│    Layer 0: 人类创始人 (Branco)          │
└────────────────┬────────────────────────┘
                 │
    ┌────────────┴────────────┐
    │                         │
┌───▼──────────────┐  ┌──────▼────────────┐
│ Layer 1: 专家     │  │ Layer 2: 业务运营  │
│ 委员会 (14人)     │◄─┤   团队 (12人)      │
│ 战略 + 产品开发   │  │   日常运营执行     │
└──────────────────┘  └───────────────────┘
```

---

## 📞 专家调用方式

### 方式1：手动调用（Task Tool）

**适用场景**: 需要 expert 的专业意见、分析、决策支持

**调用模式**:
```markdown
Task tool:
  subagent_type: general-purpose
  description: "{调用原因简述}"
  prompt: |
    {expert-name} agent,

    {具体请求内容}

    背景：{相关上下文和数据}

    请输出分析/决策到: docs/{expert-folder}/{文件名}.md
```

**示例**:
```markdown
Task tool:
  subagent_type: general-purpose
  description: "评估新产品机会"
  prompt: |
    ceo-bezos agent,

    我们发现一个新的市场机会：AI 财税咨询服务。

    背景：
    - Business 1-3 当前月收入：¥38,000
    - 市场调研显示潜在收入：¥20,000/月
    - 需要 2 个新 agent (AI-consultant, AI-support)
    - 预计开发成本：40 小时工作量

    请评估是否应该启动这个新产品线，并提供决策建议。

    输出到: docs/ceo/ai-consulting-launch-decision.md
```

### 方式2：Webhook 自动触发

**适用场景**: 特定条件满足时自动调用专家

**触发流程**:
1. Layer 2 agent 创建触发文件
2. 系统检测到触发条件
3. 自动调用对应的专家
4. 专家输出结果到指定位置

**触发文件格式**:
```markdown
# 文件位置: logs/triggers/invoke-{expert}.md

trigger: weekly_strategy_planning
expert: ceo-bezos
priority: high
created_by: project-coordinator
created_at: 2026-02-17 14:00
context: |
  Business 1 收入：¥9,500 (目标: ¥10,000)
  Business 2 线索：48 (目标: 50)
  Business 3 收入：¥19,000 (目标: ¥20,000)

  需要战略决策：是否调整资源分配
expected_output: docs/ceo/weekly-strategy-2026-02-24.md
```

**当前支持的自触发条件**:

| 触发器名称 | 触发条件 | 调用专家 | 优先级 |
|-----------|---------|---------|--------|
| `weekly_strategy_planning` | 每周日 9:00 AM | ceo-bezos | High |
| `new_product_idea` | project-coordinator 创建新产品提案 | research-thompson | Medium |
| `financial_concern` | 月收入低于目标 80% | cfo-campbell | High |
| `major_risk_detected` | quality-monitor 发现严重问题 | critic-munger | Critical |
| `technology_decision` | 需要技术选型决策 | cto-vogels | High |

---

## 🕐 响应时间 SLA

### 标准响应时间

| 专家类型 | 响应时间 SLA | 超时处理 |
|---------|------------|---------|
| **战略决策组** (ceo, cfo, critic) | 4 小时 | 升级到人类创始人 |
| **技术开发组** (cto, fullstack, devops, qa) | 6 小时 | project-coordinator 重试 |
| **市场产品组** (research, product) | 8 小时 | project-coordinator 重试 |
| **设计体验组** (ui, interaction) | 8 小时 | project-coordinator 重试 |
| **市场运营组** (marketing, operations, sales) | 8 小时 | project-coordinator 重试 |

### 优先级加速

| 优先级 | 描述 | 响应时间调整 |
|--------|------|-------------|
| **Critical** | 阻塞性问题、重大风险、收入下降 > 30% | 响应时间 ÷ 2 |
| **High** | 重要决策、影响月度目标 | 正常响应时间 |
| **Medium** | 优化建议、改进提议 | 正常响应时间 |
| **Low** | 长期规划、探索性分析 | 响应时间 × 1.5 |

---

## 📊 专家职责矩阵

### 战略决策组

| 专家 | 何时调用 | 输入 | 输出位置 |
|------|---------|------|---------|
| **ceo-bezos** | 重大战略决策、PIVOT、跨业务资源冲突 | 业务表现数据、市场机会描述 | `docs/ceo/*.md` |
| **cfo-campbell** | 财务分析、定价决策、ROI 评估 | 成本数据、收入数据、定价方案 | `docs/cfo/*.md` |
| **critic-munger** | Pre-Mortem 分析、风险评估 | 决策提案、产品发布计划 | `docs/critic/*.md` |

### 市场与产品组

| 专家 | 何时调用 | 输入 | 输出位置 |
|------|---------|------|---------|
| **research-thompson** | 市场研究、竞品分析、需求验证 | 产品概念、目标市场描述 | `docs/research/*.md` |
| **product-norman** | 产品设计、功能优先级、用户体验 | 市场研究结果、用户反馈 | `docs/product/*.md` |

### 技术与产品开发组

| 专家 | 何时调用 | 输入 | 输出位置 |
|------|---------|------|---------|
| **cto-vogels** | 技术选型、架构设计、性能优化 | 产品需求、技术约束 | `docs/cto/*.md` |
| **fullstack-dhh** | 技术实现、代码架构、开发规范 | 架构设计、功能需求 | `docs/fullstack/*.md` |
| **devops-hightower** | 部署策略、基础设施、监控 | 技术栈、性能要求 | `docs/devops/*.md` |
| **qa-specialist** | 测试计划、质量保证、bug 追踪 | 功能需求、代码提交 | `docs/qa/*.md` |

### 设计与用户体验组

| 专家 | 何时调用 | 输入 | 输出位置 |
|------|---------|------|---------|
| **ui-duarte** | UI 设计、视觉规范、设计系统 | 产品需求、交互流程 | `docs/ui/*.md` |
| **interaction-cooper** | 交互设计、用户流程、可用性 | 产品需求、用户研究结果 | `docs/interaction/*.md` |

### 市场与运营组

| 专家 | 何时调用 | 输入 | 输出位置 |
|------|---------|------|---------|
| **marketing-godin** | 营销策略、内容策略、品牌定位 | 产品信息、目标用户、预算 | `docs/marketing/*.md` |
| **operations-pg** | 运营优化、增长策略、规模化 | 运营数据、瓶颈分析 | `docs/operations/*.md` |
| **sales-strategist** | 销售策略、转化优化、定价 | 销售数据、客户反馈 | `docs/sales/*.md` |

---

## 🔄 完整调用流程

### 流程1：新产品开发

```
Step 1: project-coordinator 识别新产品机会
    │
    ├─ 创建触发文件: logs/triggers/invoke-research.md
    │
    ▼
Step 2: research-thompson 执行市场研究 (响应时间: 8h)
    │
    ├─ 输出: docs/research/new-product-market-analysis.md
    │
    ▼
Step 3: product-norman 设计产品 (响应时间: 8h)
    │
    ├─ 基于市场研究结果
    ├─ 输出: docs/product/new-product-prd-v1.md
    │
    ▼
Step 4: cto-vogels 技术评估 (响应时间: 6h)
    │
    ├─ 基于 PRD
    ├─ 输出: docs/cto/new-product-tech-evaluation.md
    │
    ▼
Step 5: cfo-campbell 财务分析 (响应时间: 4h)
    │
    ├─ 基于技术评估
    ├─ 输出: docs/cfo/new-product-economics.md
    │
    ▼
Step 6: critic-munger 风险评估 (响应时间: 4h)
    │
    ├─ 基于所有前期分析
    ├─ 输出: docs/critic/new-product-premortem.md
    │
    ▼
Step 7: ceo-bezos 最终决策 (响应时间: 4h)
    │
    ├─ 综合所有专家意见
    ├─ 输出: docs/ceo/new-product-decision.md
    │
    ▼
Step 8: 如果批准 → project-coordinator 启动开发
    │
    ├─ 调用 fullstack-dhh 实现技术
    ├─ 调用 ui-duarte 设计 UI
    ├─ 调用 qa-specialist 测试
    ├─ 调用 devops-hightower 部署
    │
    ▼
Step 9: marketing-godin 制定营销策略
    │
    ├─ 基于产品特性
    ├─ 输出: docs/marketing/new-product-launch-plan.md
    │
    ▼
Step 10: operations-pg 制定运营策略
    │
    ├─ 基于营销策略
    ├─ 输出: docs/operations/new-product-ops-plan.md
```

**总耗时**: 约 34-48 小时（如果串行），可通过并行执行缩短到 24-30 小时

### 流程2：战略性 PIVOT 决策

```
Step 1: project-coordinator 发现业务严重不达标
    │
    ├─ 例如：连续2周收入 < 目标 70%
    │
    ▼
Step 2: 立即调用 ceo-bezos (Critical 优先级)
    │
    ├─ Task tool 调用
    ├─ 提供完整业务数据
    ├─ 响应时间: 2 小时
    │
    ▼
Step 3: ceo-bezos 可能需要额外专家支持
    │
    ├─ 调用 cfo-campbell: 财务分析
    ├─ 调用 critic-munger: 风险评估
    ├─ 调用 research-thompson: 市场分析
    │
    ▼
Step 4: ceo-bezos 做出决策
    │
    ├─ 输出: docs/ceo/emergency-pivot-decision-{date}.md
    │
    ▼
Step 5: project-coordinator 执行决策
    │
    ├─ 更新 task-queue
    ├─ 通知 task-scheduler
    ├─ 调整资源分配
```

**总耗时**: 约 6-10 小时（Critical 优先级加速）

### 流程3：技术架构决策

```
Step 1: cto-vogels 或 fullstack-dhh 遇到技术选型问题
    │
    ├─ 例如：选择数据库、框架、云服务商
    │
    ▼
Step 2: project-coordinator 调用 cto-vogels
    │
    ├─ Task tool 调用
    ├─ 提供技术需求、预算约束、性能要求
    │
    ▼
Step 3: cto-vogels 技术评估
    │
    ├─ 分析 2-3 个技术方案
    ├─ 对比优劣
    ├─ 推荐方案
    ├─ 输出: docs/cto/tech-decision-{topic}.md
    │
    ▼
Step 4: 如果需要财务支持 → 调用 cfo-campbell
    │
    ├─ 评估技术成本
    ├─ 输出: docs/cfo/tech-cost-analysis.md
    │
    ▼
Step 5: project-coordinator 做出最终决策
    │
    ├─ 基于 cto + cfo 建议
    ├─ 如果 > ¥5,000 预算影响 → 升级人类创始人
```

**总耗时**: 约 8-12 小时

---

## 💡 最佳实践

### 1. 提供充分的上下文

❌ **不好的调用**:
```
ceo-bezos, 请告诉我们应该优先发展哪个业务？
```

✅ **好的调用**:
```
ceo-bezos agent,

我们需要决定 Week 3 的资源分配优先级。

背景：
- Business 1 (E-commerce): 上周收入 ¥9,500，目标 ¥10,000 (95% 达成)
- Business 2 (Tax Agency): 上周线索 48，目标 50 (96% 达成)
- Business 3 (IP Content): 上周收入 ¥19,000，目标 ¥20,000 (95% 达成)

市场机会：
- Business 1: 新产品类目开放，预计可提升 20% 收入
- Business 2: 税季来临（3-4月），预计需求增加 50%
- Business 3: 竞争加剧，需要更多内容才能维持增长

约束：
- Claude API 预算：¥2,000/月（已用 60%）
- 内容产能：最多 15 条内容/周

请评估并给出资源分配建议。

输出到: docs/ceo/week3-resource-allocation-decision.md
```

### 2. 明确输出要求

❌ **不好的输出要求**:
```
请给我一份分析报告。
```

✅ **好的输出要求**:
```
请输出到: docs/ceo/decision.md

格式要求：
1. 执行摘要（2-3 句）
2. 决策建议（明确的 YES/NO 或优先级排序）
3. 理由（3-5 点）
4. 风险提示（如果有）
5. 行动计划（下一步）
```

### 3. 尊重专家边界

- ✅ **ceo-bezos**: 做决策，不做技术实现
- ✅ **cto-vogels**: 做技术选型，不做营销策略
- ✅ **marketing-godin**: 做营销策略，不做代码架构
- ✅ **qa-specialist**: 测试质量，不做定价决策

### 4. 避免过度调用

**原则**: 优先使用 Layer 2 内部能力，仅在真正需要专家支持时调用

**应该调用专家**:
- ✅ 重大战略决策
- ✅ 新产品开发
- ✅ 技术架构选型
- ✅ 定价策略
- ✅ Pre-Mortem 风险评估

**不需要调用专家**:
- ❌ 日常内容创作（Layer 1 agents 可以处理）
- ❌ 简单的 A/B 测试（task-scheduler 可以决策）
- ❌ 常规内容质量检查（quality-monitor 可以处理）
- ❌ 日常数据分析（ecommerce-analyst 可以处理）

### 5. 及时反馈结果

当专家建议被采纳或拒绝后，project-coordinator 应该：
- 在对应的文档中添加注释
- 记录实际执行结果
- 为未来的类似决策提供参考

示例：
```markdown
# docs/ceo/week3-priority-decision.md

## CEO Decision
建议：优先 Business 2 (Tax Agency)，因为税季机会窗口短。

**Decision Date**: 2026-02-17
**Decision Maker**: ceo-bezos

---

## Execution Result (Added by project-coordinator)

**Execution Date**: 2026-02-24
**Result**: ✅ 成功

- Business 2 线索增加到 62 (目标: 50, 实际: 124%)
- Business 1 收入维持 ¥9,200 (目标: ¥8,000, 实际: 115%)
- Business 3 收入下降到 ¥17,500 (目标: ¥16,000, 实际: 109%)

**Learnings**: 优先策略有效，税季机会抓住。但 Business 3 下降需要注意，下周需要平衡。

**Next Action**: Week 4 重新平衡资源，Business 3 回到正常投入。
```

---

## 🚨 异常处理

### 情况1：专家无响应（超过 SLA）

**处理流程**:
1. project-coordinator 检查触发文件是否正确创建
2. 重试调用 1 次（增加 priority: critical）
3. 如果仍然无响应 → 升级到人类创始人
4. 人类创始人决定：手动调用专家 或 跳过此专家直接决策

### 情况2：专家之间意见冲突

**处理流程**:
1. 收集所有专家的分析文档
2. 调用 **ceo-bezos** 做最终仲裁
3. ceo-bezos 综合考虑所有意见，做出决策
4. 记录决策过程和理由
5. 如果涉及重大风险 → 升级人类创始人

### 情况3：调用成本过高（API 费用）

**预防措施**:
1. 设置每日调用上限（建议：每天最多 5 次专家调用）
2. 合并相似的咨询请求
3. 使用缓存：相似问题复用之前的专家输出
4. cfo-campbell 监控 API 成本，每周报告

**应急措施**:
- 如果 API 预算超支 → 减少专家调用频率
- 优先级：Critical > High > Medium > Low
- 必要时，project-coordinator 可以基于经验做决策，不调用专家

---

## 📚 相关文档

### 专家配置文件
- `.claude/agents/project-coordinator.md` - 已更新，包含调用专家的能力
- `docs/qa/.claude/agents/qa-specialist.md` - 新创建
- `docs/sales/.claude/agents/sales-strategist.md` - 新创建

### 组织架构文档
- `一人机器人公司-组织架构重构方案.md` - 完整的组织架构说明
- `一人机器人公司-Agents实施完成报告.md` - Layer 2 agents 的配置详情
- `一人机器人公司-Agents测试报告.md` - Layer 2 agents 的测试结果

### 工作示例
- `docs/ceo/webhook-monitor-decision.md` - CEO 决策示例
- `docs/critic/webhook-monitor-premortem.md` - Pre-Mortem 示例
- `docs/cto/tech-evaluation-v1.md` - 技术评估示例

---

## 🎓 培训和 onboarding

### 新 Agent Onboarding

当一个新 agent 加入团队时，应该：
1. 阅读本文档（`docs/EXPERT-WORKFLOW.md`）
2. 阅读组织架构文档（`一人机器人公司-组织架构重构方案.md`）
3. 查看 1-2 个专家输出的示例文档
4. 在 project-coordinator 的指导下，尝试发起一次专家调用

### 定期复习

**每月审查**:
- project-coordinator 审查过去一个月的专家调用记录
- 分析：调用频率、响应时间、决策质量
- 优化：调整 SLA、优化触发条件、更新专家能力

---

## 📝 版本历史

| 版本 | 日期 | 变更 | 作者 |
|------|------|------|------|
| v1.0 | 2026-02-17 | 初始版本，定义专家调用流程 | Claude (Sonnet 4.5) |

---

## 🙋 常见问题 (FAQ)

### Q1: project-coordinator 可以同时调用多个专家吗？

**A**: 可以，但建议有明确的顺序或并行策略：
- **顺序调用**: 后一个专家需要前一个专家的输出（如：research → product → cto）
- **并行调用**: 多个专家可以独立工作（如：marketing + sales + operations）
- **限制**: 同时最多调用 3 个专家，避免 API 过载和协调混乱

### Q2: 如果专家的建议明显不切实际怎么办？

**A**:
1. project-coordinator 可以质疑专家建议，要求重新评估
2. 提供更多上下文或约束条件
3. 如果仍无法解决 → 调用 ceo-bezos 仲裁
4. ceo-bezos 可以否决专家建议，并给出新的方向

### Q3: 人类创始人可以绕过专家直接决策吗？

**A**: 可以。人类创始人拥有最高决策权：
- 可以直接做出决策，不需要专家分析
- 可以否决任何专家的建议
- 可以要求专家重新分析或提供替代方案
- 但建议：重大决策仍应咨询专家，获得数据支持

### Q4: Layer 1 execution agents 可以直接调用专家吗？

**A**: 不可以。调用专家的权限仅限：
- ✅ project-coordinator
- ✅ 人类创始人

**原因**:
- 避免专家被频繁调用，成本失控
- 保持清晰的调用链和责任链
- Layer 1 agents 如果需要专家支持，应通过 task-scheduler → project-coordinator → 专家

### Q5: 如何评估专家调用的 ROI？

**A**: cfo-campbell 应该追踪：
- **投入**: 专家调用的 API 成本
- **产出**: 专家建议带来的收入提升、成本节约、风险避免
- **ROI 计算**: (产出价值 - 投入成本) / 投入成本
- **目标**: 专家调用的 ROI > 10:1

---

## 🚀 下一步行动

### 立即执行

- [x] 更新 project-coordinator 配置（已完成）
- [x] 创建 qa-specialist.md（已完成）
- [x] 创建 sales-strategist.md（已完成）
- [x] 编写本文档（已完成）

### 本周完成

- [ ] 创建第一个 webhook 触发测试
- [ ] 测试完整的调用流程（至少 1 次）
- [ ] 培训所有 Layer 2 agents（确保他们知道如何通过 project-coordinator 调用专家）

### 下周完成

- [ ] 实现自动化 webhook 机制
- [ ] 监控专家调用的响应时间和质量
- [ ] 优化协作流程

---

**文档创建**: 2026-02-17
**创建者**: Claude (Sonnet 4.5)
**下次审查**: 2026-02-24（1周后）

---

*本手册是活文档，会根据实际使用经验不断更新。如有建议或发现不清晰之处，请联系 project-coordinator 或人类创始人。*
