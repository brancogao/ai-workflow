#!/usr/bin/env python3
"""
飞书消息发送脚本

Usage:
    python send_message.py --webhook $WEBHOOK_URL --message "测试消息" --type text
"""

import argparse
import requests
import json
import sys


def send_text_message(webhook_url, text):
    """发送文本消息"""
    payload = {
        "msg_type": "text",
        "content": {
            "text": text
        }
    }

    response = requests.post(
        webhook_url,
        headers={"Content-Type": "application/json"},
        data=json.dumps(payload)
    )

    return response.json()


def send_post_message(webhook_url, title, content):
    """发送富文本消息"""
    payload = {
        "msg_type": "post",
        "content": {
            "post": {
                "zh_cn": {
                    "title": title,
                    "content": content
                }
            }
        }
    }

    response = requests.post(
        webhook_url,
        headers={"Content-Type": "application/json"},
        data=json.dumps(payload)
    )

    return response.json()


def main():
    parser = argparse.ArgumentParser(description="发送飞书消息")
    parser.add_argument("--webhook", required=True, help="飞书 Webhook URL")
    parser.add_argument("--message", required=True, help="消息内容")
    parser.add_argument("--type", choices=["text", "post"], default="text", help="消息类型")
    parser.add_argument("--title", help="富文本标题（仅 post 类型）")

    args = parser.parse_args()

    if args.type == "text":
        result = send_text_message(args.webhook, args.message)
    elif args.type == "post":
        if not args.title:
            print("错误：post 类型需要 --title 参数")
            sys.exit(1)

        # 简单的富文本内容
        content = [
            [{"tag": "text", "text": args.message}]
        ]
        result = send_post_message(args.webhook, args.title, content)

    print(json.dumps(result, indent=2, ensure_ascii=False))

    if result.get("StatusCode") == 0:
        print("✅ 消息发送成功")
    else:
        print("❌ 消息发送失败")
        sys.exit(1)


if __name__ == "__main__":
    main()
