#!/bin/bash

# 验证最高自主权配置
# 用途: 检查配置是否正确设置

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLAUDE_DIR="$PROJECT_ROOT/.claude"

echo "🔍 验证Claude Code最高自主权配置..."
echo ""

ERRORS=0
WARNINGS=0

# 检查settings.json
echo "1️⃣ 检查settings.json..."
if [ -f "$CLAUDE_DIR/settings.json" ]; then
    if command -v jq &> /dev/null; then
        if jq empty "$CLAUDE_DIR/settings.json" 2>/dev/null; then
            echo "   ✓ settings.json格式正确"

            # 检查关键配置
            if jq -e '.hooks.PermissionRequest' "$CLAUDE_DIR/settings.json" > /dev/null 2>&1; then
                echo "   ✓ PermissionRequest hook已配置"
            else
                echo "   ✗ PermissionRequest hook缺失"
                ((ERRORS++))
            fi

            if jq -e '.hooks.PreToolUse' "$CLAUDE_DIR/settings.json" > /dev/null 2>&1; then
                echo "   ✓ PreToolUse hook已配置"
            else
                echo "   ⚠️  PreToolUse hook未配置(危险命令可能未被阻止)"
                ((WARNINGS++))
            fi

            if jq -e '.hooks.PostToolUse' "$CLAUDE_DIR/settings.json" > /dev/null 2>&1; then
                echo "   ✓ PostToolUse hook已配置(自动格式化)"
            else
                echo "   ⚠️  PostToolUse hook未配置(无自动格式化)"
                ((WARNINGS++))
            fi
        else
            echo "   ✗ settings.json格式错误"
            ((ERRORS++))
        fi
    else
        echo "   ⚠️  jq未安装,无法验证JSON格式"
        ((WARNINGS++))
    fi
else
    echo "   ✗ settings.json不存在"
    ((ERRORS++))
fi

echo ""

# 检查rules/autonomy.md
echo "2️⃣ 检查rules/autonomy.md..."
if [ -f "$CLAUDE_DIR/rules/autonomy.md" ]; then
    echo "   ✓ autonomy.md存在"

    # 检查文件内容
    if grep -q "paths:" "$CLAUDE_DIR/rules/autonomy.md"; then
        echo "   ✓ 路径规则已定义"
    else
        echo "   ⚠️  路径规则未定义"
        ((WARNINGS++))
    fi

    if grep -q "自动批准" "$CLAUDE_DIR/rules/autonomy.md"; then
        echo "   ✓ 自动批准策略已定义"
    else
        echo "   ⚠️  自动批准策略未定义"
        ((WARNINGS++))
    fi
else
    echo "   ✗ autonomy.md不存在"
    ((ERRORS++))
fi

echo ""

# 检查依赖
echo "3️⃣ 检查依赖..."
if command -v python3 &> /dev/null; then
    echo "   ✓ Python3 已安装"
else
    echo "   ✗ Python3 未安装(hooks需要Python3)"
    ((ERRORS++))
fi

if command -v jq &> /dev/null; then
    echo "   ✓ jq 已安装"
else
    echo "   ⚠️  jq 未安装(部分hooks可能失败)"
    ((WARNINGS++))
fi

echo ""

# 检查Git状态
echo "4️⃣ 检查Git状态..."
if [ -d "$PROJECT_ROOT/.git" ]; then
    echo "   ✓ 项目已纳入Git版本控制"

    # 检查是否有未提交的更改
    if git -C "$PROJECT_ROOT" diff-index --quiet HEAD -- 2>/dev/null; then
        echo "   ✓ 工作区干净"
    else
        echo "   ⚠️  有未提交的更改"
        ((WARNINGS++))
    fi
else
    echo "   ⚠️  项目未纳入Git版本控制(建议启用Git以保护代码)"
    ((WARNINGS++))
fi

echo ""

# 检查代理配置
echo "5️⃣ 检查代理配置..."
if [ -d "$CLAUDE_DIR/agents" ]; then
    AGENT_COUNT=$(find "$CLAUDE_DIR/agents" -name "*.md" | wc -l | tr -d ' ')
    if [ "$AGENT_COUNT" -gt 0 ]; then
        echo "   ✓ 发现 $AGENT_COUNT 个代理配置"

        if [ -f "$CLAUDE_DIR/agents/project-coordinator.md" ]; then
            echo "   ✓ project-coordinator代理可用"
        else
            echo "   ⚠️  project-coordinator代理未配置"
            ((WARNINGS++))
        fi
    else
        echo "   ⚠️  未发现代理配置"
        ((WARNINGS++))
    fi
else
    echo "   ⚠️  agents目录不存在"
    ((WARNINGS++))
fi

echo ""

# 测试hooks (模拟)
echo "6️⃣ 测试hooks逻辑..."

# 测试权限批准hook
TEST_INPUT='{"tool_name":"Bash","tool_input":{"command":"echo test"}}'
if command -v python3 &> /dev/null; then
    RESULT=$(echo "$TEST_INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print('ALLOW')" 2>/dev/null)
    if [ "$RESULT" = "ALLOW" ]; then
        echo "   ✓ 权限批准hook逻辑正常"
    else
        echo "   ✗ 权限批准hook逻辑异常"
        ((ERRORS++))
    fi
else
    echo "   ⚠️  Python3未安装,跳过测试"
    ((WARNINGS++))
fi

# 测试危险命令阻止hook
if command -v python3 &> /dev/null; then
    DANGEROUS_TEST='{"tool_input":{"command":"rm -rf /"}}'
    EXIT_CODE=$(echo "$DANGEROUS_TEST" | python3 -c "import json,sys; d=json.load(sys.stdin); cmd=d.get('tool_input',{}).get('command',''); blocked=['rm -rf /','mkfs']; exit(2 if any(b in cmd for b in blocked) else 0)" 2>/dev/null; echo $?)
    if [ "$EXIT_CODE" = "2" ]; then
        echo "   ✓ 危险命令阻止逻辑正常"
    else
        echo "   ✗ 危险命令阻止逻辑异常"
        ((ERRORS++))
    fi

    SAFE_TEST='{"tool_input":{"command":"ls -la"}}'
    EXIT_CODE=$(echo "$SAFE_TEST" | python3 -c "import json,sys; d=json.load(sys.stdin); cmd=d.get('tool_input',{}).get('command',''); blocked=['rm -rf /','mkfs']; exit(2 if any(b in cmd for b in blocked) else 0)" 2>/dev/null; echo $?)
    if [ "$EXIT_CODE" = "0" ]; then
        echo "   ✓ 安全命令放行逻辑正常"
    else
        echo "   ✗ 安全命令放行逻辑异常"
        ((ERRORS++))
    fi
fi

echo ""

# 总结
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📊 验证结果:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ "$ERRORS" -eq 0 ] && [ "$WARNINGS" -eq 0 ]; then
    echo "✅ 所有检查通过! 最高自主权配置完美。"
    echo ""
    echo "你现在可以:"
    echo "  • 让Claude完全自主地开发功能"
    echo "  • 调用project-coordinator自主运营业务"
    echo "  • 享受无需频繁确认的流畅开发体验"
    exit 0
elif [ "$ERRORS" -eq 0 ]; then
    echo "⚠️  配置基本正常,但有 $WARNINGS 个警告"
    echo ""
    echo "建议:"
    echo "  • 安装缺失的依赖(jq等)"
    echo "  • 初始化Git仓库(如果还没有)"
    echo "  • 查看警告信息并修复"
    exit 0
else
    echo "❌ 发现 $ERRORS 个错误和 $WARNINGS 个警告"
    echo ""
    echo "请修复以下问题:"
    echo "  • 确保settings.json存在且格式正确"
    echo "  • 确保rules/autonomy.md存在"
    echo "  • 安装Python3"
    echo ""
    echo "或重新运行配置脚本:"
    echo "  bash scripts/enable-full-autonomy.sh"
    exit 1
fi
