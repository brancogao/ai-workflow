# Agent Teams规划 - 文档索引

**生成时间**: 2026-02-18
**文档套件版本**: v1.0

---

## 📚 文档清单

### 1. 完整规划文档 (1,575行)
**文件**: `docs/AGENT_TEAMS_CAPABILITY_ARCHITECTURE.md` (50KB)

**包含内容**:
- 架构总览和三层体系
- Business 1 (电商): 4个岗位详细规划
- Business 2 (财税): 4个岗位详细规划
- Business 3 (IP): 3个岗位详细规划
- 每个岗位的:
  - 职责矩阵
  - 能力架构
  - Skills依赖
  - KPI体系
  - Line 1工作流
  - Line 2调用场景
- 三大业务对比总结
- 能力缺口识别
- 后续行动计划

**适合**:
- 深入了解某个岗位的详细规划
- 实施具体业务单元
- 设计协作流程

---

### 2. 快速参考卡片 (277行)
**文件**: `docs/AGENT_TEAMS_QUICK_REFERENCE.md` (8.4KB)

**包含内容**:
- 三大业务单元一览表
- 11个岗位快速查询
- Line 1/Line 2工作流
- KPI体系总结
- Skills优先级对比
- 专家调用频率对比
- 快速启动检查清单

**适合**:
- 快速查询岗位信息
- 对比不同业务单元
- 检查启动准备

---

### 3. 实施路线图 (506行)
**文件**: `docs/AGENT_TEAMS_IMPLEMENTATION_ROADMAP.md` (10KB)

**包含内容**:
- Phase 1: 核心能力建设 (第1-2周)
  - Week 1: Business 1启动
  - Week 2: Business 2和3启动
- Phase 2: 专家连接 (第3周)
  - Line 2调用测试
  - Webhook配置
  - Escalation流程
- Phase 3: 能力优化 (第4周+)
  - 监控体系
  - Skills优化
- 完成检查清单
- 里程碑目标
- 常见问题解决

**适合**:
- 按步骤实施规划
- 追踪实施进度
- 解决实施问题

---

## 🎯 使用指南

### 场景1: 刚开始了解规划

**推荐阅读顺序**:
1. 本文档 (索引)
2. `AGENT_TEAMS_QUICK_REFERENCE.md` (快速了解概览)
3. `AGENT_TEAMS_CAPABILITY_ARCHITECTURE.md` (深入了解细节)

### 场景2: 准备实施某个业务单元

**推荐步骤**:
1. 查看 `AGENT_TEAMS_QUICK_REFERENCE.md` 找到对应业务
2. 查看 `AGENT_TEAMS_CAPABILITY_ARCHITECTURE.md` 详细规划
3. 按照 `AGENT_TEAMS_IMPLEMENTATION_ROADMAP.md` 执行

### 场景3: 需要调用专家支持

**推荐步骤**:
1. 查看 `AGENT_TEAMS_CAPABILITY_ARCHITECTURE.md` 中的Line 2章节
2. 确认需要调用的专家
3. 准备背景信息
4. 通过project-coordinator调用

### 场景4: 遇到实施问题

**推荐步骤**:
1. 查看 `AGENT_TEAMS_IMPLEMENTATION_ROADMAP.md` 中的常见问题
2. 查看对应业务的详细规划
3. 如果是技术问题,调用cto-vogels
4. 如果是策略问题,调用相应专家

---

## 📊 文档统计

| 文档 | 行数 | 大小 | 用途 |
|------|------|------|------|
| 能力架构完整规划 | 1,575 | 50KB | 详细参考 |
| 快速参考卡片 | 277 | 8.4KB | 快速查询 |
| 实施路线图 | 506 | 10KB | 执行指南 |
| **总计** | **2,358** | **68.4KB** | **完整套件** |

---

## 🏢 业务单元快速链接

### Business 1: 内容电商
- **完整规划**: 第60-320行 (AGENT_TEAMS_CAPABILITY_ARCHITECTURE.md)
- **快速参考**: 第26-61行 (AGENT_TEAMS_QUICK_REFERENCE.md)
- **实施指南**: 第27-72行 (AGENT_TEAMS_IMPLEMENTATION_ROADMAP.md)

### Business 2: 财税服务
- **完整规划**: 第322-660行 (AGENT_TEAMS_CAPABILITY_ARCHITECTURE.md)
- **快速参考**: 第63-109行 (AGENT_TEAMS_QUICK_REFERENCE.md)
- **实施指南**: 第74-124行 (AGENT_TEAMS_IMPLEMENTATION_ROADMAP.md)

### Business 3: IP内容
- **完整规划**: 第662-960行 (AGENT_TEAMS_CAPABILITY_ARCHITECTURE.md)
- **快速参考**: 第111-147行 (AGENT_TEAMS_QUICK_REFERENCE.md)
- **实施指南**: 第126-176行 (AGENT_TEAMS_IMPLEMENTATION_ROADMAP.md)

---

## 🎯 关键概念

### Line 1: 日常运营线路
- 业务单元内部横向协作
- 内容创作 → 发布 → 分析 → 优化
- 每日执行,持续迭代

### Line 2: 专家支持线路
- 向上调用Layer 1专家
- 战略决策、技术支持、合规审查
- 按需调用,响应时间SLA

### 能力架构
- Skills: Claude Code技能
- Tools: 外部工具和API
- Knowledge: 业务知识库
- Capabilities: 内置能力

---

## 📞 获取帮助

**查看文档**:
```bash
# 查看索引
cat docs/AGENT_TEAMS_INDEX.md

# 查看完整规划
cat docs/AGENT_TEAMS_CAPABILITY_ARCHITECTURE.md

# 查看快速参考
cat docs/AGENT_TEAMS_QUICK_REFERENCE.md

# 查看实施路线图
cat docs/AGENT_TEAMS_IMPLEMENTATION_ROADMAP.md
```

**调用专家**:
```
"project-coordinator, 我需要{expert-name}的支持。
背景: {详细说明}
输出到: docs/{folder}/{file}.md"
```

---

## ✅ 快速检查

在开始实施前,确保:

- [ ] 已阅读快速参考文档
- [ ] 了解Line 1和Line 2的区别
- [ ] 明确要优先启动的业务单元
- [ ] 准备好对应的Skills
- [ ] 配置好必要的外部工具
- [ ] 建立了performance-metrics追踪

---

**索引版本**: v1.0
**最后更新**: 2026-02-18
**维护者**: project-coordinator + Claude Code

---

**开始你的Agent Teams之旅!** 🚀
