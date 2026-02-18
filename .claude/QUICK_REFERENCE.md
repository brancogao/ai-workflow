# 🚀 最高自主权配置快速参考

## 一键启用

```bash
bash scripts/enable-full-autonomy.sh
```

## 验证配置

```bash
bash scripts/verify-autonomy.sh
```

---

## 当前配置状态

✅ **最高自主权已启用**

### 启用的功能

**1. 自动批准权限请求**
- 所有权限请求自动批准(ALLOW)
- 无需手动确认

**2. 危险命令保护**
- 自动阻止系统级危险命令
- 保护: `rm -rf /`, `mkfs`, `dd if=...`等

**3. 自动代码格式化**
- Python: 自动运行black
- JavaScript/TypeScript: 自动运行prettier

**4. 自主开发规则**
- 自动决策技术方案
- 自动应用代码规范
- 自动运行测试和lint
- 自动提交代码

---

## 使用示例

### 完全自主开发

```
你: 请自主完成用户认证系统的开发,从设计到部署

Claude: [自动执行]
1. 分析需求和现有代码
2. 设计数据库schema
3. 实现API端点
4. 编写测试
5. 运行测试和lint
6. 格式化代码
7. Git commit + push
8. 部署到开发环境
9. 生成文档
10. 报告完成状态
```

### Project Coordinator自主运营

```
你: 调用project-coordinator自主运营本周的business-2-tax-agency业务

Claude: [调用project-coordinator代理]
1. 审查上周performance-metrics.md
2. 分析市场机会和竞争态势
3. 制定本周策略(内容数量、目标leads等)
4. 分配任务给task-scheduler
5. 监控Layer 1代理执行
6. 动态调整资源分配
7. 质量检查(quality-monitor)
8. 生成飞书周报
```

### 紧急修复

```
你: 生产环境出现登录bug,请紧急修复

Claude: [快速响应]
1. 创建hotfix分支
2. 定位问题
3. 编写失败测试
4. 实现修复
5. 验证测试通过
6. Commit + push
7. 报告修复内容
8. 建议部署步骤
```

---

## 自主决策原则

当面临选择时,我按此优先级决策:

1. **技术选型**: 项目已有技术栈 > 推荐技术 > 最简方案
2. **代码规范**: 项目规范 > 行业标准 > 个人风格
3. **测试策略**: 必须有测试,覆盖率目标80%
4. **Git提交**: Conventional Commits规范
5. **错误处理**: 自动修复 → 重试 → 报告

---

## 自动批准的操作

✅ **无需确认**
- 所有文件操作(读/写/编辑)
- 所有Git操作(commit/push/merge)
- 包管理(npm install等)
- 测试和构建
- 数据库迁移(开发环境)
- 部署到开发/测试环境

⚠️ **需要确认**
- 部署到生产环境
- 超过¥5000的资源分配
- 删除主数据库
- 修改生产环境密钥

🚫 **始终阻止**
- `rm -rf /` 或 `rm -rf /*`
- `mkfs`
- `dd if=... of=/dev/sd...`
- Fork bomb

---

## 配置文件位置

```
.claude/
├── settings.json          # Hooks配置
├── rules/
│   └── autonomy.md        # 自主开发规则
└── AUTONOMY_CONFIG.md     # 完整配置文档
```

---

## 撤销自主权

```bash
# 恢复标准模式
rm .claude/settings.json
rm .claude/rules/autonomy.md

# 或恢复备份
mv .claude/settings.json.backup.* .claude/settings.json
```

---

## 监控和日志

**操作日志**: `logs/claude-autonomy-{date}.log`

**Git历史**: 所有操作都有git commit记录

**周报**: project-coordinator自动生成周报

---

## 安全保障

即使最高自主权,仍有保护:

1. ✅ Git版本控制 - 随时可回滚
2. ✅ 危险命令阻止 - 系统级保护
3. ✅ 操作日志 - 完整记录
4. ✅ 质量监控 - quality-monitor代理
5. ✅ 可撤销 - 随时恢复标准模式

---

## 推荐工作流

### 日常开发

```
1. 描述任务目标
2. 我自主完成开发
3. 查看完成报告
4. (可选)审查代码
```

### 业务运营

```
1. 调用project-coordinator
2. 等待周报
3. 查看业务指标
4. (可选)调整策略
```

### 大型重构

```
1. 描述重构目标
2. 我制定详细计划
3. (可选)你审查计划
4. 我执行重构
5. 查看完成报告
```

---

## 常见问题

**Q: 会执行危险操作吗?**
A: 不会。PreToolUse hook阻止所有系统级危险命令。

**Q: 如何知道做了什么?**
A: 查看git log + 操作日志 + 完成报告。

**Q: 可以部分启用吗?**
A: 可以。编辑settings.json和autonomy.md,只启用需要的功能。

**Q: 出错了怎么办?**
A: 使用git revert回滚,或删除配置恢复标准模式。

**Q: 适合团队吗?**
A: 当前配置适合个人开发。团队使用需要额外配置审批流程。

---

## 获取帮助

- 完整文档: `.claude/AUTONOMY_CONFIG.md`
- Hooks参考: `.claude/skills/legacy-to-ai-ready/references/hooks-patterns.md`
- Rules参考: `.claude/skills/legacy-to-ai-ready/references/rules-patterns.md`

---

**配置时间**: 2026-02-18
**配置版本**: v1.0
**维护者**: Claude Code
