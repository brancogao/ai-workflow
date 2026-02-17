#!/bin/bash
# 飞书集成测试脚本

set -e

echo "🔍 测试飞书 Webhook 配置..."
echo ""

# 加载环境变量
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
    echo "✅ 环境变量已加载"
else
    echo "❌ 错误: .env 文件不存在"
    exit 1
fi

# 检查环境变量
if [ -z "$FEISHU_WEBHOOK_URL" ]; then
    echo "❌ 错误: FEISHU_WEBHOOK_URL 环境变量未设置"
    echo ""
    echo "请在 .env 文件中设置："
    echo "FEISHU_WEBHOOK_URL=https://open.feishu.cn/open-apis/bot/v2/hook/你的token"
    exit 1
fi

echo "📡 Webhook URL: ${FEISHU_WEBHOOK_URL:0:50}..."
echo ""
echo "🚀 发送测试消息..."
echo ""

# 发送测试消息
python3 .claude/skills/feishu-integration/scripts/send_message.py \
  --webhook "$FEISHU_WEBHOOK_URL" \
  --message "✅ 飞书集成测试成功！

时间: $(date '+%Y-%m-%d %H:%M:%S')
状态: 配置正确
项目: 一人机器人公司

系统组件：
- project-coordinator ✅
- 12个业务 agents ✅
- 专家委员会 ✅
- 飞书集成 ✅

来源: test_feishu.sh" \
  --type text

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 飞书集成配置正确！"
    echo ""
    echo "下一步："
    echo "1. 测试发送卡片消息："
    echo "   python3 .claude/skills/feishu-integration/scripts/send_card.py \\"
    echo "     --webhook \$FEISHU_WEBHOOK_URL \\"
    echo "     --template daily_report \\"
    echo "     --data '{\"b1_revenue\": 1500, \"b1_rate\": 150}'"
    echo ""
    echo "2. 查看完整文档："
    echo "   cat .claude/skills/feishu-integration/SKILL.md"
else
    echo ""
    echo "❌ 飞书集成配置失败"
    echo ""
    echo "请检查："
    echo "1. Webhook URL 是否正确"
    echo "2. 飞书机器人是否已添加到群组"
    echo "3. 网络连接是否正常"
    echo ""
    echo "参考诊断文档："
    echo "   cat 一人机器人公司-飞书集成配置问题诊断.md"
    exit 1
fi
