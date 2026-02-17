#!/usr/bin/env python3
"""
n8n 工作流触发脚本

Usage:
    python trigger_workflow.py --webhook daily-report --payload '{"manual": true}'
"""

import argparse
import requests
import json
import sys
import os
from dotenv import load_dotenv


def trigger_workflow(webhook_name, payload):
    """触发 n8n 工作流"""
    # 加载环境变量
    load_dotenv()

    n8n_base_url = os.getenv("N8N_WEBHOOK_URL", "http://localhost:5678/webhook")
    webhook_url = f"{n8n_base_url}/{webhook_name}"

    try:
        response = requests.post(
            webhook_url,
            headers={"Content-Type": "application/json"},
            data=json.dumps(payload),
            timeout=10
        )

        return response.json()

    except requests.exceptions.RequestException as e:
        print(f"❌ 请求失败: {e}")
        sys.exit(1)


def main():
    parser = argparse.ArgumentParser(description="触发 n8n 工作流")
    parser.add_argument("--webhook", required=True, help="Webhook 名称")
    parser.add_argument("--payload", default="{}", help="请求载荷（JSON 字符串）")

    args = parser.parse_args()

    # 解析 payload
    try:
        payload = json.loads(args.payload)
    except json.JSONDecodeError:
        print("错误：--payload 参数不是有效的 JSON")
        sys.exit(1)

    # 触发工作流
    print(f"🚀 触发工作流: {args.webhook}")
    result = trigger_workflow(args.webhook, payload)

    print(json.dumps(result, indent=2, ensure_ascii=False))
    print("✅ 工作流触发成功")


if __name__ == "__main__":
    main()
