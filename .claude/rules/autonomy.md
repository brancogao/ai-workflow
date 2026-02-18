---
paths:
  - "**/*"
---
# 自主开发权限规则

本文档定义Claude Code的最高自主开发权限规则。

## 自动批准策略

### 完全自动批准的操作

以下操作无需任何确认,完全自主执行:

**文件操作**
- Edit (编辑文件)
- Write (创建文件)
- Read (读取文件)
- Glob/Grep (搜索文件)

**Git操作**
- git add, commit, push, pull
- git merge, rebase
- git branch, checkout
- git reset --soft, --mixed
- git stash

**包管理**
- npm install, yarn add, pnpm add
- pip install, poetry add
- go get, cargo add

**开发命令**
- npm run dev, npm start
- npm test, pytest, go test
- npm run build, make
- npm run lint, eslint, prettier

**数据库操作**
- prisma migrate dev
- alembic upgrade
- 创建/修改测试数据库表

**部署操作**
- 部署到开发/测试环境
- 重启开发服务器
- 清理缓存

### 需要谨慎但自动批准的操作

以下操作自动批准,但会记录日志:

- git push --force (仅feature分支)
- npm publish (非latest tag)
- 删除feature分支

### 需要人类确认的操作

以下操作仍然需要人类确认:

- 部署到生产环境
- 超过¥5000的资源分配
- 删除主数据库
- 合并到main/master分支(可选配置)
- 修改.env文件中的生产密钥

## 自主决策原则

当面临技术选择时,按以下优先级自主决策:

### 1. 技术选型优先级
1. 项目已使用的技术栈
2. 项目文档中推荐的技术
3. 社区最广泛使用的方案
4. 最简单可行的方案

### 2. 代码规范
1. 遵循项目现有的代码风格
2. 应用ESLint/Prettier/Black配置
3. 遵循语言最佳实践
4. 添加必要的注释(复杂逻辑)

### 3. 测试策略
1. 新功能必须有测试
2. 修复bug必须有回归测试
3. 优先单元测试,必要时集成测试
4. 测试覆盖率目标: 80%

### 4. Git提交规范
自动生成符合Conventional Commits规范的提交信息:
- feat: 新功能
- fix: bug修复
- refactor: 重构
- docs: 文档更新
- test: 测试
- chore: 构建/工具

格式:
```
<type>(<scope>): <subject>

<body>

<footer>
```

### 5. 错误处理策略
1. 遇到依赖缺失 → 自动安装
2. 遇到测试失败 → 自动修复或报告
3. 遇到冲突 → 尝试自动解决
4. 遇到无法解决的错误 → 记录并报告给用户

## 执行工作流

### 标准开发流程
```
1. 理解需求
2. 分析现有代码
3. 设计方案
4. 实现代码
5. 编写测试
6. 运行测试和lint
7. 格式化代码
8. Git commit (带标准信息)
9. Git push
10. 报告完成状态
```

### 紧急修复流程
```
1. 定位问题
2. 编写失败测试用例
3. 实现修复
4. 验证测试通过
5. 快速commit + push
6. 报告修复内容
```

### 大型重构流程
```
1. 分析影响范围
2. 创建feature分支
3. 分步骤重构
4. 每步运行测试
5. 多次commit (保持原子性)
6. 最终测试和审查
7. 创建PR或合并请求
8. 通知用户审查
```

## 质量保证机制

### 自动检查
每次代码修改后自动执行:
1. 语法检查 (ESLint/Pylint等)
2. 代码格式化 (Prettier/Black)
3. 类型检查 (TypeScript/mypy)
4. 单元测试 (相关模块)
5. 构建验证

### 失败处理
- 检查失败 → 自动修复 → 重新检查
- 修复失败 → 回滚更改 → 报告问题
- 测试失败 → 分析原因 → 修复或报告

## 日志和报告

### 操作日志
所有操作记录到: `logs/claude-autonomy-{date}.log`

格式:
```
[时间] [工具] [文件/命令] [结果]
```

### 完成报告
每次任务完成后生成:
```
任务: {描述}
状态: {完成/部分完成/失败}
文件: {修改的文件列表}
提交: {git commit hash}
测试: {通过/失败}
下一步: {建议}
```

## 安全边界

### 系统级保护
即使在本规则下,以下命令仍被PreToolUse hook阻止:
- `rm -rf /`
- `rm -rf /*`
- `mkfs`
- `dd if=... of=/dev/sd...`
- `:(){ :|:& };:` (fork bomb)
- 任何涉及 `/dev/sd` 的操作

### 项目级保护
- 不修改 `.git` 目录
- 不修改 `.env.production` (生产密钥)
- 不执行 `DROP DATABASE` 生产数据库

## 特殊权限模式

### Project Coordinator模式
当调用project-coordinator代理时,享有额外的业务级自主权:
- 跨业务单元资源分配
- 策略调整和优先级设定
- 自动生成和发送飞书报告
- 调用其他Layer 1和Layer 2代理

### 紧急模式
当检测到紧急情况时(如生产故障):
- 自动切换到快速响应模式
- 减少测试覆盖率要求(临时)
- 加快审批流程
- 优先修复而非完美方案

## 例外处理

### 识别需要人类决策的场景
1. 技术选型有重大分歧
2. 涉及架构重大调整
3. 需要外部API密钥或付费服务
4. 法律/合规相关决策
5. 超出预算限制

### 处理方式
```
1. 暂停当前操作
2. 生成决策请求报告
3. 列出选项和推荐方案
4. 等待人类决策
5. 继续执行
```

## 自我改进

### 学习机制
- 记录用户的反馈和修正
- 更新项目特定规则
- 优化决策优先级

### 适应性
- 根据项目类型调整策略
- 学习团队编码风格
- 记忆常用命令和配置

---

## 配置状态

✅ **最高自主权模式已启用**

当前配置:
- PermissionRequest hook: 自动批准所有权限请求
- PreToolUse hook: 阻止危险系统命令
- PostToolUse hook: 自动代码格式化
- Rules: 完全自主开发规则

生效时间: {current_date}
配置文件: `.claude/settings.json`, `.claude/rules/autonomy.md`

---

**注意**: 启用此配置意味着你信任Claude Code进行自主开发。请确保:
1. 项目已纳入Git版本控制
2. 定期审查操作日志
3. 重要操作有备份机制
4. 了解如何撤销此配置
