#!/usr/bin/env python3
"""
飞书卡片消息发送脚本

Usage:
    python send_card.py --webhook $WEBHOOK_URL --template daily_report --data '{"b1_revenue": 1500}'
"""

import argparse
import requests
import json
import sys
import os
from pathlib import Path


def load_template(template_name):
    """加载卡片模板"""
    template_dir = Path(__file__).parent.parent / "assets" / "templates"
    template_file = template_dir / f"{template_name}.json"

    if not template_file.exists():
        print(f"错误：模板 {template_name} 不存在")
        sys.exit(1)

    with open(template_file, 'r', encoding='utf-8') as f:
        return json.load(f)


def render_card(template, data):
    """渲染卡片（替换模板变量）"""
    card_str = json.dumps(template, ensure_ascii=False)

    # 简单的变量替换
    for key, value in data.items():
        placeholder = f"{{{{{key}}}}}"
        card_str = card_str.replace(placeholder, str(value))

    return json.loads(card_str)


def send_card_message(webhook_url, card):
    """发送卡片消息"""
    response = requests.post(
        webhook_url,
        headers={"Content-Type": "application/json"},
        data=json.dumps(card)
    )

    return response.json()


def main():
    parser = argparse.ArgumentParser(description="发送飞书卡片消息")
    parser.add_argument("--webhook", required=True, help="飞书 Webhook URL")
    parser.add_argument("--template", required=True, help="卡片模板名称")
    parser.add_argument("--data", required=True, help="卡片数据（JSON 字符串）")

    args = parser.parse_args()

    # 解析数据
    try:
        data = json.loads(args.data)
    except json.JSONDecodeError:
        print("错误：--data 参数不是有效的 JSON")
        sys.exit(1)

    # 加载模板
    template = load_template(args.template)

    # 渲染卡片
    card = render_card(template, data)

    # 发送消息
    result = send_card_message(args.webhook, card)

    print(json.dumps(result, indent=2, ensure_ascii=False))

    if result.get("StatusCode") == 0:
        print("✅ 卡片消息发送成功")
    else:
        print("❌ 卡片消息发送失败")
        sys.exit(1)


if __name__ == "__main__":
    main()
