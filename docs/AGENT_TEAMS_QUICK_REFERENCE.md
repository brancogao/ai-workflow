# Agent Teams规划 - 快速参考卡片

**生成时间**: 2026-02-18
**完整文档**: `docs/AGENT_TEAMS_CAPABILITY_ARCHITECTURE.md`

---

## 📊 三大业务单元一览

| 业务 | 类型 | 目标 | 核心能力 | 特点 |
|------|------|------|---------|------|
| **Business 1** | 内容电商 | ¥10,000+/月 | 内容创作+带货 | 快速迭代,多平台 |
| **Business 2** | 专业服务 | 50线索+20课程/月 | 专业+合规 | 高合规要求 |
| **Business 3** | IP内容 | ¥20,000+/月 | IP+AI工具 | 技术密集 |

---

## 🏢 Business 1: E-commerce内容电商

### Agent Team (3人)

```
电商内容经理
    ├─ 核心职责: 策略制定、团队协调、质量控制
    ├─ 关键技能: analytics-interpretation, social-media-analyzer
    ├─ KPI: ¥10,000+/月营收, 100条内容/月
    └─ Line 2: 调用ceo-bezos(战略)、sales-strategist(转化)

电商内容创作者
    ├─ 核心职责: 选题策划、脚本创作、多平台适配
    ├─ 关键技能: video-script-writer, ad-copy-generator, social-repurposer
    ├─ KPI: 3-5条脚本/日, >95%合格率
    └─ Line 2: 调用marketing-godin(创意)、research-thompson(市场)

电商发布专员
    ├─ 核心职责: 平台管理、内容发布、互动运营
    ├─ 关键技能: social-repurposer, social-media-analyzer
    ├─ KPI: >98%发布成功率, >5%互动率
    └─ Line 2: 调用marketing-godin(平台策略)

电商数据分析师
    ├─ 核心职责: 数据分析、趋势识别、决策支持
    ├─ 关键技能: analytics-interpretation, executive-dashboard-generator
    ├─ KPI: 1份周报/周, >80%建议采纳率
    └─ Line 2: 调用cfo-campbell(财务)、operations-pg(运营)
```

---

## 🏢 Business 2: Tax Agency财税服务

### Agent Team (3人)

```
财税内容经理
    ├─ 核心职责: 内容策略、合规审核、团队管理
    ├─ 关键技能: analytics-interpretation, content-optimizer + 财税知识
    ├─ KPI: 50+线索/周, 100%合规率
    └─ Line 2: 高频调用critic-munger(合规)、cfo-campbell(定价)

财税内容创作者
    ├─ 核心职责: 财税主题策划、专业内容创作
    ├─ 关键技能: video-script-writer, content-optimizer, seo-optimizer + 财税专业知识
    ├─ KPI: 2-3条脚本/日, >9.5/10专业度
    └─ Line 2: 调用critic-munger(合规)、research-thompson(政策)

财税线索转化专员
    ├─ 核心职责: 线索收集、客户跟进、转化路径管理
    ├─ 关键技能: lead-research-assistant, social-media-analyzer
    ├─ KPI: 50+线索/周, >20%高意向转化率
    └─ Line 2: 调用sales-strategist(转化优化)

财税课程推广专员
    ├─ 核心职责: 课程管理、推广策略、转化优化
    ├─ 关键技能: content-optimizer, seo-optimizer, analytics-interpretation
    ├─ KPI: 20单+/月, >5%课程转化率
    └─ Line 2: 调用product-norman(课程)、cfo-campbell(定价)
```

**特殊性**: Business 2有**最高合规要求**,需频繁调用critic-munger进行风险评估。

---

## 🏢 Business 3: IP Content短视频数字人

### Agent Team (3人)

```
IP策略经理
    ├─ 核心职责: IP定位、内容策略、AI工具集成
    ├─ 关键技能: content-research, analytics-interpretation
    ├─ KPI: ¥20,000+/月销售额, >10%爆款率
    └─ Line 2: 高频调用cto-vogels(AI)、devops-hightower(自动化)

IP内容制作人
    ├─ 核心职责: 选题策划、文案创作、AI工具管理
    ├─ 关键技能: video-script-writer, video-hook-generator, thumbnail-concept-generator
    ├─ KPI: 3-5条脚本/日, >80%原创度
    └─ Line 2: 调用cto-vogels(技术)、marketing-godin(创意)

IP变现优化师
    ├─ 核心职责: 数据监控、爆款分析、变现优化
    ├─ 关键技能: analytics-interpretation, executive-dashboard-generator
    ├─ KPI: ¥20,000+/月, >300% ROI
    └─ Line 2: 调用ceo-bezos(商业模式)、sales-strategist(变现)
```

**特殊性**: Business 3**技术密集型**,需高频调用cto-vogels和devops-hightower集成AI工具。

---

## 🔄 Line 1: 日常运营线路

### 工作流程(所有业务通用)

```
早晨 (9:00 AM)
├─ 审查昨日数据
├─ 检查task-queue状态
├─ 分配今日任务
└─ 处理紧急问题

工作中 (持续)
├─ 执行核心任务
├─ 内容创作/发布/分析
├─ 协调资源
└─ 质量把关

结束 (6:00 PM)
├─ 收集日报
├─ 更新performance-metrics.md
├─ 标记escalation问题
└─ 准备次日计划
```

### 核心产出

| 产物 | 频率 | 存储位置 |
|------|------|---------|
| 任务队列 | 每日 | `business-{1,2,3}/task-queue.md` |
| 绩效指标 | 每日更新 | `business-{1,2,3}/performance-metrics.md` |
| 内容日历 | 持续更新 | `business-{1,2,3}/content-calendar.md` |
| 周度报告 | 每周 | `business-{1,2,3}/logs/weekly-report-{date}.md` |

---

## 🚀 Line 2: 专家支持线路

### 调用流程

```
1. 业务单元识别需要专家支持的问题
2. 准备详细背景信息和数据
3. 通过project-coordinator调用专家
   Task tool:
     subagent_type: general-purpose
     description: "专家咨询"
     prompt: "{expert-name} agent, 请提供{具体支持}
              背景: {详细说明}
              输出到: docs/{expert-folder}/{topic}.md"
4. 接收专家分析和建议
5. 实施专家方案
6. 向project-coordinator反馈结果
```

### 专家调用频率对比

| 专家 | Business 1 | Business 2 | Business 3 |
|------|-----------|-----------|-----------|
| **ceo-bezos** | 低 | 中 | 中 |
| **cfo-campbell** | 中 | **极高** | 低 |
| **critic-munger** | 低 | **极高** | 低 |
| **cto-vogels** | 低 | 低 | **极高** |
| **devops-hightower** | 低 | 低 | **极高** |
| **sales-strategist** | 高 | **极高** | 高 |
| **marketing-godin** | 中 | 中 | 高 |

---

## 🎯 能力架构要点

### Skills优先级

**Business 1 (内容创作导向)**:
1. `video-script-writer` ⭐⭐⭐⭐⭐
2. `ad-copy-generator` ⭐⭐⭐⭐⭐
3. `social-repurposer` ⭐⭐⭐⭐⭐
4. `analytics-interpretation` ⭐⭐⭐⭐

**Business 2 (专业+合规导向)**:
1. `video-script-writer` + 财税专业知识 ⭐⭐⭐⭐⭐
2. `lead-research-assistant` ⭐⭐⭐⭐⭐
3. `content-optimizer` ⭐⭐⭐⭐⭐
4. `critic-munger`(consultation) ⭐⭐⭐⭐⭐

**Business 3 (IP+AI工具导向)**:
1. `video-script-writer` ⭐⭐⭐⭐⭐
2. `video-hook-generator` ⭐⭐⭐⭐⭐
3. `analytics-interpretation` ⭐⭐⭐⭐⭐
4. `cto-vogels`(consultation) ⭐⭐⭐⭐⭐

---

## 📊 KPI体系总结

### Business 1 KPIs

| 指标 | 目标 | 追踪 |
|------|------|------|
| 月度营收 | ¥10,000+ | 每月 |
| 内容产出 | 100条/月 | 每周 |
| 内容合格率 | >95% | 每周 |
| 互动率 | >5% | 每周 |

### Business 2 KPIs

| 指标 | 目标 | 追踪 |
|------|------|------|
| 周新增线索 | 50+ | 每周 |
| 课程销售 | 20单+/月 | 每月 |
| 专业度评分 | >9.5/10 | 每条 |
| 合规率 | 100% | 每条 |

### Business 3 KPIs

| 指标 | 目标 | 追踪 |
|------|------|------|
| 月度销售额 | ¥20,000+ | 每月 |
| 内容原创度 | >80% | 每条 |
| 爆款率 | >10% | 每月 |
| ROI | >300% | 每月 |

---

## ⚡ 快速启动检查清单

### Business 1 启动
- [ ] 配置Skills (video-script-writer, ad-copy-generator, social-repurposer)
- [ ] 创建task-queue.md和performance-metrics.md
- [ ] 设立3个平台账号(抖音/视频号/小红书)
- [ ] 准备首批产品清单
- [ ] 开始创作首批9条视频

### Business 2 启动
- [ ] 配置Skills + 创建knowledge-base
- [ ] 设立合规审核流程
- [ ] 创建leads/目录结构
- [ ] 准备课程内容
- [ ] 开始创作首批7条财税视频

### Business 3 启动
- [ ] 配置Skills + 集成外部AI工具(TTS/视频合成)
- [ ] 定义IP人设和定位
- [ ] 分析对标账号(10个)
- [ ] 创建选题库(50个)
- [ ] 开始创作首批5条视频

---

## 📞 支持与资源

**完整文档**: `docs/AGENT_TEAMS_CAPABILITY_ARCHITECTURE.md`
**组织架构**: `一人机器人公司-组织架构重构完成报告.md`
**专家调用**: `docs/EXPERT-WORKFLOW.md`
**文档索引**: `docs/README.md`

**project-coordinator调用**:
```
"project-coordinator, 我需要为{business-name}调用{expert-name}专家。
背景: [详细说明]
请帮助我调用专家并输出到docs/{folder}/{file}.md"
```

---

**卡片版本**: v1.0
**最后更新**: 2026-02-18
