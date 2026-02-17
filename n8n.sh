#!/bin/bash
# n8n 服务管理脚本

set -e

N8N_PORT=5678
N8N_URL="http://localhost:5678"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查 n8n 是否安装
check_installation() {
    if ! command -v n8n &> /dev/null; then
        log_error "n8n 未安装"
        echo "安装命令: npm install -g n8n"
        exit 1
    fi
    log_info "n8n 已安装: $(which n8n)"
}

# 检查 n8n 进程
check_process() {
    local pid=$(ps aux | grep '[n]8n start' | awk '{print $2}' | head -1)
    if [ -n "$pid" ]; then
        echo "$pid"
    fi
}

# 启动 n8n
start_n8n() {
    log_info "启动 n8n..."

    local pid=$(check_process)
    if [ -n "$pid" ]; then
        log_warn "n8n 已在运行 (PID: $pid)"
        return 0
    fi

    # 检查端口是否被占用
    if lsof -i :$N8N_PORT &> /dev/null; then
        log_error "端口 $N8N_PORT 已被占用"
        lsof -i :$N8N_PORT
        exit 1
    fi

    # 后台启动 n8n
    nohup n8n start > /tmp/n8n.log 2>&1 &
    local n8n_pid=$!

    log_info "n8n 启动中... (PID: $n8n_pid)"

    # 等待服务启动
    local max_attempts=30
    local attempt=1
    while [ $attempt -le $max_attempts ]; do
        if curl -s http://localhost:$N8N_PORT/healthz > /dev/null 2>&1; then
            log_info "✅ n8n 启动成功"
            log_info "Web UI: $N8N_URL"
            log_info "日志文件: /tmp/n8n.log"
            return 0
        fi
        sleep 1
        attempt=$((attempt + 1))
    done

    log_error "n8n 启动超时"
    log_info "查看日志: tail -f /tmp/n8n.log"
    exit 1
}

# 停止 n8n
stop_n8n() {
    log_info "停止 n8n..."

    local pid=$(check_process)
    if [ -z "$pid" ]; then
        log_warn "n8n 未在运行"
        return 0
    fi

    log_info "发送 SIGTERM 信号到进程 $pid"
    kill -SIGTERM $pid

    # 等待进程结束
    local max_attempts=10
    local attempt=1
    while [ $attempt -le $max_attempts ]; do
        if ! ps -p $pid > /dev/null 2>&1; then
            log_info "✅ n8n 已停止"
            return 0
        fi
        sleep 1
        attempt=$((attempt + 1))
    done

    log_warn "进程未响应，发送 SIGKILL 信号"
    kill -SIGKILL $pid
    sleep 1

    if ! ps -p $pid > /dev/null 2>&1; then
        log_info "✅ n8n 已强制停止"
        return 0
    else
        log_error "无法停止 n8n"
        exit 1
    fi
}

# 重启 n8n
restart_n8n() {
    log_info "重启 n8n..."
    stop_n8n
    sleep 2
    start_n8n
}

# 查看 n8n 状态
status_n8n() {
    log_info "n8n 状态检查"
    echo ""

    # 检查安装
    check_installation
    echo ""

    # 检查进程
    local pid=$(check_process)
    if [ -n "$pid" ]; then
        log_info "进程状态: 运行中 (PID: $pid)"
        ps -p $pid -o pid,ppid,%cpu,%mem,vsz,rss,etime,command | tail -1
    else
        log_warn "进程状态: 未运行"
    fi
    echo ""

    # 检查端口
    if lsof -i :$N8N_PORT &> /dev/null; then
        log_info "端口 $N8N_PORT: 已监听"
        lsof -i :$N8N_PORT
    else
        log_warn "端口 $N8N_PORT: 未监听"
    fi
    echo ""

    # 健康检查
    log_info "健康检查..."
    if curl -s http://localhost:$N8N_PORT/healthz > /dev/null 2>&1; then
        local health=$(curl -s http://localhost:$N8N_PORT/healthz)
        log_info "健康状态: ✅ $health"
    else
        log_error "健康状态: ❌ 无响应"
    fi
    echo ""

    # 访问信息
    log_info "访问信息:"
    echo "  Web UI: $N8N_URL"
    echo "  Webhook: $N8N_URL/webhook"
    echo "  健康检查: $N8N_URL/healthz"
    echo ""
    log_info "日志文件: /tmp/n8n.log"
}

# 查看日志
logs_n8n() {
    if [ -f /tmp/n8n.log ]; then
        tail -f /tmp/n8n.log
    else
        log_error "日志文件不存在: /tmp/n8n.log"
        exit 1
    fi
}

# 测试 webhook
test_webhook() {
    local webhook_name=${1:-test}

    log_info "测试 webhook: $webhook_name"

    local webhook_url="$N8N_URL/webhook/$webhook_name"

    log_info "发送测试请求到: $webhook_url"

    curl -X POST \
        -H "Content-Type: application/json" \
        -d "{\"test\": true, \"timestamp\": \"$(date -Iseconds)\"}" \
        "$webhook_url"

    echo ""
    log_info "测试完成"
}

# 主函数
main() {
    local command=${1:-status}

    case $command in
        start)
            start_n8n
            ;;
        stop)
            stop_n8n
            ;;
        restart)
            restart_n8n
            ;;
        status)
            status_n8n
            ;;
        logs)
            logs_n8n
            ;;
        test)
            test_webhook $2
            ;;
        *)
            echo "用法: $0 {start|stop|restart|status|logs|test [webhook-name]}"
            echo ""
            echo "命令:"
            echo "  start           启动 n8n"
            echo "  stop            停止 n8n"
            echo "  restart         重启 n8n"
            echo "  status          查看状态"
            echo "  logs            查看日志"
            echo "  test [name]     测试 webhook"
            exit 1
            ;;
    esac
}

main "$@"
