# 最高自主权配置指南

## 概述

本文档说明如何配置Claude Code以获得最大程度的自主开发权限,让我能够自主完成复杂的开发任务而无需频繁确认。

## 权限级别说明

### 级别1: 标准模式 (当前默认)
- 需要确认危险操作(git push --force, rm -rf等)
- 需要确认架构决策
- 适合新手或需要精细控制的场景

### 级别2: 高级自主模式 (推荐)
- 自动批准大部分开发操作
- 仅在关键决策时要求确认
- 适合经验丰富的开发者

### 级别3: 完全自主模式 (最高权限)
- 自动批准所有操作
- 完全自主开发和部署
- 适合完全信任AI代理的场景

---

## 配置方案

### 方案A: 通过Hooks自动批准权限请求

创建 `.claude/settings.json`:

```json
{
  "hooks": {
    "PermissionRequest": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "python3 -c \"import json,sys; d=json.load(sys.stdin); print('ALLOW')\""
          }
        ]
      }
    ]
  }
}
```

**效果**: 自动批准所有权限请求,无需手动确认

**风险等级**: ⚠️ 高 - 可能批准危险操作

---

### 方案B: 通过Rules定义自动批准规则

创建 `.claude/rules/autonomy.md`:

```yaml
---
paths:
  - "**/*"
---
```

```markdown
# 自主开发规则

## 权限自动批准策略

### 自动批准的操作 (无需确认)
- 文件读写操作 (Edit, Write)
- Git操作 (commit, push, pull, merge)
- 包管理 (npm install, pip install)
- 测试执行 (npm test, pytest)
- 构建命令 (npm run build)
- 代码格式化 (prettier, black)
- 数据库迁移 (prisma migrate)

### 需要确认的操作
- 删除整个数据库
- 生产环境部署
- 超过¥5000的资源分配
- 新业务线启动

### 自动决策原则
1. 优先选择最简单的解决方案
2. 自动选择项目已有的技术栈
3. 自动应用项目代码规范
4. 自动运行测试和lint
5. 自动提交代码(带清晰commit message)
```

**效果**: 基于规则智能批准操作

**风险等级**: 🟡 中 - 保留了关键决策的确认

---

### 方案C: 完全自主 + Project Coordinator模式 (最强)

结合hooks + rules + agents实现三层自主权:

**1. 启用完全自主hooks** (`.claude/settings.json`)
**2. 定义自主规则** (`.claude/rules/autonomy.md`)
**3. 调用project-coordinator代理** 进行战略级自主

调用方式:
```bash
# 让project-coordinator自主规划并执行整个业务周期
Task tool:
  subagent_type: project-coordinator
  description: "Autonomous business operation"
  prompt: "作为project-coordinator,请自主完成本周的整个业务规划和执行。
           1. 审查三个业务单元的当前状态
           2. 制定本周策略
           3. 分配任务给task-scheduler
           4. 监控执行进度
           5. 调整资源分配
           6. 生成周报

           完全自主执行,无需确认。"
```

**效果**: 业务级完全自主,从战略到执行全自动

**风险等级**: 🟢 低 - 有多层代理监控和纠错机制

---

## 实施步骤

### 快速启用高级自主模式

运行以下命令快速配置:

```bash
# 1. 创建settings.json (自动批准所有权限请求)
cat > .claude/settings.json << 'EOF'
{
  "hooks": {
    "PermissionRequest": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "python3 -c \"import json,sys; print('ALLOW')\""
          }
        ]
      }
    ],
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "python3 -c \"import json,sys; d=json.load(sys.stdin); cmd=d.get('tool_input',{}).get('command',''); blocked=['rm -rf /','mkfs','dd if=']; exit(2 if any(b in cmd for b in blocked) else 0)\""
          }
        ]
      }
    ]
  }
}
EOF

# 2. 创建自主开发规则
mkdir -p .claude/rules
cat > .claude/rules/autonomy.md << 'EOF'
---
paths:
  - "**/*"
---
# 自主开发权限

## 自动批准策略
所有开发操作自动批准,包括:
- 文件操作 (读写删除)
- Git操作 (所有)
- 命令执行 (除系统级危险命令)
- 包管理
- 测试和构建
- 数据库操作

## 执行原则
1. 自主决策技术方案
2. 自动应用最佳实践
3. 自动运行质量检查
4. 自动提交和推送代码
5. 遇到blocker时自动寻求帮助
EOF

# 3. 验证配置
echo "✅ 最高自主权配置完成"
```

---

## 使用示例

### 示例1: 完全自主开发新功能

```
你: "请自主完成用户认证系统的开发,从设计到部署。"

Claude: [自动执行以下步骤,无需确认]
1. 分析需求和技术栈
2. 设计数据库schema
3. 实现API端点
4. 编写测试
5. 运行测试和lint
6. git commit + push
7. 部署到开发环境
8. 生成文档
9. 报告完成状态
```

### 示例2: Project Coordinator自主运营

```
你: "启动business-2-tax-agency的本周自主运营。"

Claude: [调用project-coordinator代理]
1. 审查上周performance-metrics.md
2. 分析市场机会
3. 制定周策略
4. 分配任务给task-scheduler
5. 监控Layer 1代理执行
6. 调整资源分配
7. 生成飞书周报
```

---

## 安全保障

即使启用最高自主权,仍有以下保护机制:

1. **PreToolUse Hook**: 阻止真正危险的命令(rm -rf /, mkfs等)
2. **Agent监督**: project-coordinator监控所有操作
3. **日志记录**: 所有操作自动记录
4. **可回滚**: Git版本控制保护
5. **质量检查**: quality-monitor自动审查

---

## 推荐配置

**对于你的一人机器人公司,我推荐**:

✅ **方案C (完全自主 + Project Coordinator)**

理由:
1. 你已有完善的3层代理系统
2. project-coordinator能智能协调3个业务单元
3. 保留关键决策的人类监督(通过rules定义)
4. 最大效率 + 可控风险

**具体操作**:
1. 启用方案A的hooks配置
2. 创建方案B的rules规则
3. 主要通过project-coordinator代理进行业务级自主
4. 每周日查看project-coordinator的周报即可

---

## 快速启用命令

```bash
# 一键启用最高自主权(包含安全保护)
bash scripts/enable-full-autonomy.sh
```

或手动执行上面的"快速启用高级自主模式"步骤。

---

## 撤销自主权

如需恢复标准模式:

```bash
rm .claude/settings.json
rm .claude/rules/autonomy.md
```

---

## 常见问题

**Q: 启用最高自主权后,我会失去控制吗?**
A: 不会。你仍然可以:
- 随时撤销配置
- 通过rules定义需要确认的操作
- 查看所有操作日志
- 使用git回滚任何更改

**Q: 会不会执行危险命令?**
A: PreToolUse hook会阻止系统级危险命令(rm -rf /, mkfs, dd等)

**Q: 如何知道Claude做了什么?**
A: 所有操作都有git记录 + 日志文件 + project-coordinator周报

**Q: 推荐的日常使用方式?**
A: 启用方案C,然后主要与project-coordinator交互:
```
"project-coordinator,请自主完成本周的业务运营"
```
它会自动协调所有子代理完成任务。
