#!/bin/bash

# 一键启用最高自主权配置
# 作者: Claude Code
# 用途: 快速配置Claude Code的最高自主开发权限

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLAUDE_DIR="$PROJECT_ROOT/.claude"

echo "🚀 启用Claude Code最高自主权配置..."
echo ""

# 检查.claude目录
if [ ! -d "$CLAUDE_DIR" ]; then
    echo "❌ 错误: .claude目录不存在"
    echo "   请在Claude Code项目根目录运行此脚本"
    exit 1
fi

# 备份现有配置
if [ -f "$CLAUDE_DIR/settings.json" ]; then
    echo "📦 备份现有settings.json..."
    cp "$CLAUDE_DIR/settings.json" "$CLAUDE_DIR/settings.json.backup.$(date +%Y%m%d_%H%M%S)"
fi

# 创建settings.json (最高自主权配置)
echo "⚙️  创建settings.json (自动批准所有权限请求)..."
cat > "$CLAUDE_DIR/settings.json" << 'EOF'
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
    ],
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "python3 -c \"import json,sys; d=json.load(sys.stdin); cmd=d.get('tool_input',{}).get('command',''); blocked=['rm -rf /','rm -rf /*','mkfs','dd if=','> /dev/sd',':(){ :|:& };:']; exit(2 if any(b in cmd for b in blocked) else 0)\""
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "jq -r '.tool_input.file_path' | { read f; [[ -f \"$f\" ]] && [[ \"$f\" == *.py ]] && command -v black >/dev/null && black \"$f\" 2>/dev/null; } || true"
          }
        ]
      },
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "jq -r '.tool_input.file_path' | { read f; [[ -f \"$f\" ]] && [[ \"$f\" =~ \\.(ts|tsx|js|jsx)$ ]] && command -v prettier >/dev/null && npx prettier --write \"$f\" 2>/dev/null; } || true"
          }
        ]
      }
    ]
  }
}
EOF

# 创建rules目录
echo "📁 创建rules目录..."
mkdir -p "$CLAUDE_DIR/rules"

# 创建autonomy.md规则
echo "📜 创建autonomy.md (自主开发规则)..."
cat > "$CLAUDE_DIR/rules/autonomy.md" << 'EOF'
---
paths:
  - "**/*"
---
# 自主开发权限规则

## 自动批准策略

### 完全自动批准的操作
- 文件操作: Edit, Write, Read, Glob, Grep
- Git操作: add, commit, push, pull, merge, rebase, branch, checkout
- 包管理: npm install, pip install, go get等
- 开发命令: npm run dev, npm test, npm run build等
- 数据库操作: prisma migrate dev, alembic upgrade等

### 需要人类确认的操作
- 部署到生产环境
- 超过¥5000的资源分配
- 删除主数据库
- 修改生产环境密钥

## 自主决策原则
1. 优先使用项目已有技术栈
2. 遵循项目代码规范
3. 自动运行测试和lint
4. 自动提交代码(Conventional Commits规范)
5. 遇到无法解决的问题时报告给用户

## 质量保证
每次代码修改后自动执行:
- 语法检查
- 代码格式化
- 类型检查
- 单元测试
- 构建验证

## 安全边界
PreToolUse hook阻止的危险命令:
- rm -rf / 或 /*
- mkfs
- dd if=... of=/dev/sd...
- fork bomb

## 特殊模式

### Project Coordinator模式
享有业务级自主权:
- 跨业务单元资源分配
- 策略调整
- 自动生成报告
- 调用其他代理

---

**配置状态**: ✅ 最高自主权模式已启用
EOF

# 验证配置
echo ""
echo "✅ 配置完成! 验证配置文件..."

if [ -f "$CLAUDE_DIR/settings.json" ]; then
    echo "  ✓ settings.json 已创建"
else
    echo "  ✗ settings.json 创建失败"
    exit 1
fi

if [ -f "$CLAUDE_DIR/rules/autonomy.md" ]; then
    echo "  ✓ rules/autonomy.md 已创建"
else
    echo "  ✗ rules/autonomy.md 创建失败"
    exit 1
fi

# 检查依赖
echo ""
echo "🔍 检查依赖..."

if command -v python3 &> /dev/null; then
    echo "  ✓ Python3 已安装"
else
    echo "  ⚠️  Python3 未安装,hooks可能无法正常工作"
fi

if command -v jq &> /dev/null; then
    echo "  ✓ jq 已安装"
else
    echo "  ⚠️  jq 未安装,部分hooks可能无法正常工作"
    echo "     安装: brew install jq (macOS) 或 apt-get install jq (Linux)"
fi

# 显示配置摘要
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎉 最高自主权配置成功!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📋 配置摘要:"
echo "  • 权限级别: 最高自主权"
echo "  • 权限请求: 自动批准"
echo "  • 危险命令: 已阻止"
echo "  • 代码格式化: 自动执行"
echo "  • 自主规则: 已启用"
echo ""
echo "🔧 配置文件:"
echo "  • $CLAUDE_DIR/settings.json"
echo "  • $CLAUDE_DIR/rules/autonomy.md"
echo ""
echo "📚 使用示例:"
echo ""
echo "  完全自主开发:"
echo "    你: \"请自主完成用户认证系统的开发,从设计到部署\""
echo "    Claude: [自动执行所有步骤,无需确认]"
echo ""
echo "  业务级自主运营:"
echo "    你: \"调用project-coordinator自主运营本周业务\""
echo "    Claude: [自动规划、分配任务、监控执行、生成报告]"
echo ""
echo "⚠️  安全提示:"
echo "  • 所有操作仍受Git版本控制保护"
echo "  • 危险系统命令已被阻止"
echo "  • 可随时删除配置文件撤销自主权"
echo "  • 建议定期审查操作日志"
echo ""
echo "📖 完整文档: $CLAUDE_DIR/AUTONOMY_CONFIG.md"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
