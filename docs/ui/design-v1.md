# Webhook Debugger UI Design v1

> Design Lead: Matías Duarte 思维模型
> Date: 2026-02-17
> Status: Design Specification

---

## 一、设计哲学

### 核心原则

**Material Metaphor（材质隐喻）**
- 界面元素像真实世界的物体：有层级、有阴影、有触感
- 卡片组件浮于背景之上，通过 elevation 传达信息层级
- 主操作区（Replay 按钮）有更高的 elevation，吸引用户注意力

**Bold, Graphic, Intentional（大胆、图形化、有意图）**
- Typography 是 UI 的骨架：使用等宽字体展示代码，无衬线字体展示 UI
- 颜色有明确语义：Indigo = 品牌色、Green = 成功、Red = 失败、Gray = 中性
- 每个像素都有存在的理由

**Motion Provides Meaning（动效赋予意义）**
- 列表加载使用骨架屏（skeleton），而非 loading spinner
- 新 webhook 到达时从顶部滑入，有 200ms 的入场动画
- 详情面板展开有平滑过渡，告诉用户空间关系

**Adaptive Design（自适应设计）**
- 移动端：列表全屏，详情使用 bottom sheet
- 桌面端：左侧列表 + 右侧详情的分栏布局
- 触摸目标最小 44x44px

---

## 二、配色方案

### 色彩系统（基于 Tailwind CSS）

```
主色调（Indigo - 技术感、专业、可信赖）
├── indigo-600    #4F46E5   Primary Actions, Links
├── indigo-700    #4338CA   Hover States
├── indigo-100    #E0E7FF   Backgrounds, Badges
└── indigo-50     #EEF2FF   Page Background

中性色（Slate - 比纯灰更有温度）
├── slate-900     #0F172A   Primary Text
├── slate-600     #475569   Secondary Text
├── slate-400     #94A3B8   Placeholders, Borders
├── slate-200     #E2E8F0   Dividers
├── slate-100     #F1F5F9   Card Background
└── slate-50      #F8FAFC   Page Background

语义色
├── Success
│   ├── emerald-600   #059669   Success Text
│   ├── emerald-100   #D1FAE5   Success Background
│   └── emerald-500   #10B981   Status Dot
├── Error
│   ├── red-600       #DC2626   Error Text
│   ├── red-100       #FEE2E2   Error Background
│   └── red-500       #EF4444   Error Status Dot
└── Warning
    ├── amber-600     #D97706   Warning Text
    └── amber-100     #FEF3C7   Warning Background

代码/数据色（Syntax Highlighting）
├── cyan-600      #0891B2   Keys
├── purple-600    #9333EA   Strings
├── orange-600    #EA580C   Numbers
└── slate-500     #64748B   Punctuation
```

### 配色使用规则

| 元素 | 颜色 | 说明 |
|------|------|------|
| 页面背景 | slate-50 | 主背景 |
| 卡片背景 | white | 纯白，配合 shadow |
| 主按钮 | indigo-600 | 品牌色，hover indigo-700 |
| 次按钮 | slate-100 | 低调，hover slate-200 |
| 链接文字 | indigo-600 | 与主按钮一致 |
| 代码背景 | slate-900 | 深色主题 |
| 代码文字 | slate-100 | 浅色文字 |
| 状态-成功 | emerald-600 | 200 OK |
| 状态-失败 | red-600 | 4xx/5xx |
| 时间戳 | slate-400 | 次要信息 |

---

## 三、Typography

### 字体系统

```
UI Font: Inter (Google Fonts)
- 开源免费，中文兼容良好
- 数字等宽，适合数据展示
- 可读性强，适合开发者工具

Code Font: JetBrains Mono (Google Fonts)
- 专为开发者设计
- 连字支持
- 等宽清晰
```

### 字号层级（基于 4px 网格）

| 名称 | 字号 | 行高 | 字重 | 使用场景 |
|------|------|------|------|----------|
| display | 48px | 56px | 700 | Landing Hero 标题 |
| h1 | 32px | 40px | 700 | 页面标题 |
| h2 | 24px | 32px | 600 | 区块标题 |
| h3 | 18px | 28px | 600 | 卡片标题 |
| body | 16px | 24px | 400 | 正文 |
| body-sm | 14px | 20px | 400 | 次要文字、标签 |
| caption | 12px | 16px | 400 | 时间戳、辅助信息 |
| code | 14px | 20px | 400 | 代码展示 |
| code-sm | 12px | 16px | 400 | 行内代码 |

---

## 四、间距系统

### 基于 8px 网格

```
space-1:  4px   微间距（icon 和文字之间）
space-2:  8px   紧凑间距（同一组元素）
space-3:  12px  标准紧凑
space-4:  16px  标准间距（默认）
space-6:  24px  中等间距（区块之间）
space-8:  32px  大间距（section 之间）
space-12: 48px  超大间距（页面区块）
space-16: 64px  巨大间距（hero 区）
```

---

## 五、Elevation 系统

```
elevation-0:  none                    无阴影（flat 元素）
elevation-1:  0 1px 2px rgba(0,0,0,0.05)   微浮（卡片）
elevation-2:  0 4px 6px rgba(0,0,0,0.07)   中浮（hover 状态）
elevation-3:  0 10px 15px rgba(0,0,0,0.1)  高浮（下拉菜单、模态框）
elevation-4:  0 20px 25px rgba(0,0,0,0.15) 最高浮（Toast、关键操作）
```

---

## 六、页面设计

### 6.1 Landing Page

#### 页面结构

```
┌─────────────────────────────────────────────────────────────┐
│                      NAVIGATION BAR                         │
│  Logo    Features  Pricing  Docs    [GitHub Login]          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│                     HERO SECTION                            │
│                                                             │
│         Never Lose a Webhook Again                          │
│         90 days of history. One-click replay.               │
│                                                             │
│         [Get Started Free]  [View Demo]                     │
│                                                             │
│         ┌─────────────────────────────────────────┐         │
│         │  Terminal Preview (Live Demo)           │         │
│         │                                         │         │
│         │  $ curl https://whdbg.io/hook/demo     │         │
│         │  { "status": "captured", ... }         │         │
│         └─────────────────────────────────────────┘         │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│                   PROBLEM SECTION                           │
│                                                             │
│    "Your webhook failed 3 days ago.                        │
│     The log has expired. Good luck figuring it out."       │
│                                                             │
│    [Illustration: frustrated developer]                     │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│                   SOLUTION SECTION                          │
│                                                             │
│    ┌─────────┐  ┌─────────┐  ┌─────────┐                   │
│    │ 90 Days │  │  Replay │  │ Search  │                   │
│    │ History │  │ Instant │  │ Anything│                   │
│    └─────────┘  └─────────┘  └─────────┘                   │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│                 COMPARISON TABLE                            │
│                                                             │
│    Feature          | Us    | Webhook.site | ngrok          │
│    ─────────────────┼───────┼──────────────┼───────         │
│    History          | 90d   | 7d           | None           │
│    Search           | Yes   | No           | No             │
│    Replay           | Yes   | Yes          | No             │
│    Price (Pro)      | $9    | Usage-based  | $8             │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│                    PRICING SECTION                          │
│                                                             │
│    ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │
│    │    FREE      │  │     PRO      │  │    TEAM      │    │
│    │    $0/mo     │  │    $9/mo     │  │   $29/mo     │    │
│    │              │  │              │  │              │    │
│    │ 500 requests │  │ 5000 requests│  │ Unlimited    │    │
│    │ 7 days       │  │ 90 days      │  │ 90 days      │    │
│    │ 1 endpoint   │  │ 10 endpoints │  │ Unlimited    │    │
│    │              │  │              │  │ Team share   │    │
│    │ [Start Free] │  │ [Subscribe]  │  │ [Contact]    │    │
│    └──────────────┘  └──────────────┘  └──────────────┘    │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│                     FAQ SECTION                             │
│                                                             │
│    Q: How does 90-day history work?                        │
│    Q: Can I use this for production webhooks?              │
│    Q: What payment methods do you accept?                  │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│                   CTA SECTION                               │
│                                                             │
│         Ready to debug smarter?                             │
│         [Get Started Free - No Credit Card Required]        │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                       FOOTER                                │
│  Logo  |  Docs  |  Privacy  |  Terms  |  GitHub            │
└─────────────────────────────────────────────────────────────┘
```

#### Hero Section 详细设计

```
Typography:
- 主标题: display (48px/700) - slate-900
- 副标题: h2 (24px/400) - slate-600
- CTA 按钮: body (16px/600) - white on indigo-600

Layout:
- 最大宽度: 1280px
- 内容居中，两侧留白
- Hero 内容占 60%，Demo 占 40%（桌面端）
- 移动端垂直堆叠

Terminal Demo:
- 背景: slate-900
- 圆角: rounded-lg (8px)
- 窗口控件: 三个圆点 (red/yellow/green)
- 代码字体: JetBrains Mono
- 打字机效果动画
```

#### Feature Cards 设计

```
Card Structure:
┌─────────────────────────────────┐
│  [Icon 24x24]                   │
│                                 │
│  Feature Title                  │
│  h3 (18px/600)                  │
│                                 │
│  Feature description text       │
│  body-sm (14px/400)             │
│  slate-600                      │
└─────────────────────────────────┘

样式:
- 背景: white
- 圆角: rounded-xl (12px)
- 内边距: p-6 (24px)
- 阴影: elevation-1
- Hover: elevation-2, 轻微上移 (-2px)
- 图标: indigo-600
```

#### Pricing Cards 设计

```
Free Card:
- 边框: slate-200
- 背景: white
- 按钮: 次要按钮 (slate-100)

Pro Card (Recommended):
- 边框: indigo-600 (2px)
- 背景: white
- 标签: "Most Popular" badge
- 按钮: 主按钮 (indigo-600)
- 整体稍大 (scale-105)

Team Card:
- 边框: slate-200
- 背景: white
- 按钮: 次要按钮

共同样式:
- 圆角: rounded-2xl (16px)
- 内边距: p-8 (32px)
- 标题: h2 (24px/700)
- 价格: display (48px/700) + /mo (body)
- 功能列表: 左侧对勾图标 + body-sm
```

---

### 6.2 Dashboard

#### 整体布局

```
┌─────────────────────────────────────────────────────────────────┐
│  SIDEBAR  │                MAIN CONTENT                         │
│  (240px)  │                                                     │
│           │  ┌─────────────────────────────────────────────┐    │
│  ┌─────┐  │  │              TOP BAR                        │    │
│  │Logo │  │  │  Endpoint Selector  │  Search  │  Avatar   │    │
│  └─────┘  │  └─────────────────────────────────────────────┘    │
│           │                                                     │
│  Endpoints│  ┌─────────────────────────────────────────────┐    │
│  ├ All    │  │                                         │    │
│  ├ Stripe │  │         WEBHOOK LIST                    │    │
│  ├ GitHub │  │         (Left Panel)                    │    │
│  └ + New  │  │                                         │    │
│           │  │                                         │    │
│  Account  │  │         ┌─────────────────────────────┐ │    │
│  ├ Plan   │  │         │    DETAIL PANEL             │ │    │
│  ├ Docs   │  │         │    (Right Panel)            │ │    │
│  └ Logout │  │         │                             │ │    │
│           │  │         │    Headers │ Body │ Info   │ │    │
│           │  │         │                             │ │    │
│           │  │         │    [Content Area]           │ │    │
│           │  │         │                             │ │    │
│           │  │         │    ┌─────────────────────┐  │ │    │
│           │  │         │    │ Replay Controls     │  │ │    │
│           │  │         │    └─────────────────────┘  │ │    │
│           │  │         └─────────────────────────────┘ │    │
│           │  └─────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
```

#### Sidebar 设计

```
Width: 240px (fixed)
Background: slate-900
Text: slate-100 (primary), slate-400 (secondary)

Logo Area:
- 高度: 64px
- Logo: 白色文字 + 小图标
- 底部边框: slate-700

Section Headers:
- 字号: caption (12px)
- 颜色: slate-500
- 大写字母
- margin-top: 24px

Endpoint List:
- 每项高度: 40px
- 左边距: 16px
- 右边距: 8px
- 圆角: rounded-lg
- 激活状态: bg-slate-800
- Hover: bg-slate-800/50
- 图标: 小圆点 (endpoint 状态色)

New Endpoint Button:
- 文字: "+ New Endpoint"
- 样式: 虚线边框, slate-600
- Hover: slate-500, 实线

Bottom Section:
- 用户头像 (32x32)
- Plan badge
- Logout 链接
```

#### Top Bar 设计

```
Height: 64px
Background: white
Border-bottom: slate-200

Elements (从左到右):
1. Endpoint URL Display (主区域)
   - 格式: https://whdbg.io/hook/abc123
   - 字体: JetBrains Mono, code (14px)
   - 颜色: slate-600
   - 右侧: Copy 按钮 (icon only)
   - 最右侧: 下拉选择器（多端点时显示）

2. Search Box
   - 宽度: 280px
   - Placeholder: "Search webhooks..."
   - Icon: 搜索图标 (左侧)
   - 快捷键提示: ⌘K (右侧，灰色)
   - 背景: slate-50
   - Focus: indigo-100 ring

3. User Avatar
   - 圆形, 36x36px
   - GitHub 头像
   - 点击显示下拉: Profile, Plan, Logout
```

#### Webhook List Panel 设计

```
Width: 40% (min 320px, max 480px)
Background: slate-50
Border-right: slate-200

Filter Bar:
- 高度: 48px
- 背景: white
- 元素: Source dropdown, Status dropdown, Clear button
- 下拉样式: 紧凑，图标+文字

List Item:
┌────────────────────────────────────────┐
│ ● 2 minutes ago                        │
│ POST /hook/abc123                      │
│ Stripe                    200 OK       │
└────────────────────────────────────────┘

样式:
- 高度: 72px
- 背景: white (激活: indigo-50)
- Hover: slate-50
- 底部边框: slate-100
- 内边距: 16px

时间戳:
- 相对时间: "2m ago", "1h ago", "Yesterday", "Feb 15"
- 颜色: slate-400
- 字号: caption (12px)
- 新请求: 前面有实心圆点 (indigo-500)

来源标识:
- 自动检测: Stripe, GitHub, Shopify, Slack, Other
- Logo 或文字标签
- 颜色区分（可选）

状态码:
- 2xx: emerald-600, "200 OK"
- 4xx: amber-600, "400 Bad Request"
- 5xx: red-600, "500 Internal Error"

空状态:
- 图标: 空信箱
- 文字: "No webhooks yet"
- 副标题: "Send a webhook to your endpoint URL"
- 显示 URL + Copy 按钮
```

#### Detail Panel 设计

```
Width: 60% (flex-grow)
Background: white

Header:
- 高度: 64px
- 左侧: 时间戳 + 来源
- 右侧: Actions (Share, Copy All, Close)

Tabs:
- 高度: 48px
- 背景: transparent
- 激活: 底部 indigo-600 线条
- 标签: Headers, Body, Info
- 字号: body-sm (14px)

Tab Content Area:

[Headers Tab]
┌─────────────────────────────────────────┐
│ Key                 │ Value             │
│ ────────────────────┼────────────────── │
│ Content-Type        │ application/json  │
│ Stripe-Signature    │ t=1234,v1=abc...  │
│ User-Agent          │ Stripe/1.0        │
└─────────────────────────────────────────┘

样式:
- 表格布局
- Key: JetBrains Mono, slate-600
- Value: JetBrains Mono, slate-900
- 行高: 40px
- 可复制: Hover 显示 Copy 按钮

[Body Tab]
┌─────────────────────────────────────────┐
│ {                                       │
│   "id": "evt_1234567890",               │
│   "type": "payment_intent.succeeded",   │
│   "data": {                             │
│     "object": { ... }                   │
│   }                                     │
│ }                                       │
└─────────────────────────────────────────┘

样式:
- 背景: slate-900
- 文字: slate-100
- 字体: JetBrains Mono
- 语法高亮: Keys(cyan), Strings(purple), Numbers(orange)
- 行号: 左侧灰色
- 可折叠: 长内容支持折叠
- 格式化: 自动美化 JSON

[Info Tab]
┌─────────────────────────────────────────┐
│ Request ID:     req_abc123              │
│ Received:       Feb 17, 2026 10:23:45   │
│ Method:         POST                    │
│ Query Params:   none                    │
│ Size:           1.2 KB                  │
│ Source IP:      34.x.x.x (Stripe)       │
└─────────────────────────────────────────┘

样式:
- 两列布局
- Key: slate-500
- Value: slate-900
- 行高: 32px

Replay Controls (固定在底部):
┌─────────────────────────────────────────┐
│ Replay to: [http://localhost:3000    ▼] │
│                        [🔄 Replay]      │
│                                         │
│ Last replay: 2 minutes ago → 200 OK     │
└─────────────────────────────────────────┘

样式:
- 背景: slate-50
- 边框顶部: slate-200
- 高度: 自动 (约 120px)
- 内边距: 16px

Replay URL Input:
- 宽度: 100%
- 下拉: 最近使用的 URL
- Placeholder: "Enter target URL"

Replay Button:
- 主按钮样式 (indigo-600)
- 图标 + 文字
- Loading 状态: 旋转图标

Replay Result:
- 成功: emerald-600 背景, 显示响应时间
- 失败: red-100 背景, 显示错误信息
```

---

### 6.3 Onboarding Flow

#### First-time User Experience

```
Step 1: Welcome Modal (登录后首次展示)
┌─────────────────────────────────────────┐
│                                         │
│         Welcome to Webhook Debugger!    │
│                                         │
│         Your endpoint is ready:         │
│                                         │
│    ┌─────────────────────────────────┐  │
│    │ https://whdbg.io/hook/abc123   │  │
│    │                         [Copy] │  │
│    └─────────────────────────────────┘  │
│                                         │
│    Quick setup guides:                  │
│    [Stripe] [GitHub] [Shopify] [More]  │
│                                         │
│    [Start Debugging →]                  │
│                                         │
└─────────────────────────────────────────┘

Step 2: Waiting State
- 空状态显示
- 实时轮询，无需刷新
- "Waiting for first webhook..." + 动画

Step 3: First Webhook Celebration
- Toast: "First webhook received!"
- 简短的 confetti 动画 (可选)
- 自动选中第一个 webhook
- 高亮 Detail Panel
```

---

## 七、组件库

### 7.1 原子组件

#### Button

```css
/* 变体 */
.btn-primary {
  background: indigo-600;
  color: white;
  padding: 10px 20px;
  border-radius: 8px;
  font-weight: 600;
  hover: background-indigo-700;
  active: scale-95;
}

.btn-secondary {
  background: slate-100;
  color: slate-700;
  /* ... */
}

.btn-ghost {
  background: transparent;
  color: slate-600;
  hover: background-slate-100;
}

/* 尺寸 */
.btn-sm: padding 6px 12px, font 14px
.btn-md: padding 10px 20px, font 16px
.btn-lg: padding 14px 28px, font 18px

/* 状态 */
.btn-loading: opacity 0.7, cursor-wait, 显示 spinner
.btn-disabled: opacity 0.5, cursor-not-allowed
```

#### Input

```css
/* 默认样式 */
.input {
  background: white;
  border: 1px solid slate-200;
  border-radius: 8px;
  padding: 10px 14px;
  font-size: 14px;
  color: slate-900;
  placeholder: slate-400;
}

.input:focus {
  border-color: indigo-600;
  ring: 2px indigo-100;
  outline: none;
}

.input-error {
  border-color: red-500;
  ring: 2px red-100;
}

/* 搜索框特化 */
.input-search {
  padding-left: 40px; /* 图标空间 */
  background: slate-50;
}
```

#### Badge

```css
.badge {
  display: inline-flex;
  align-items: center;
  padding: 4px 10px;
  border-radius: 9999px;
  font-size: 12px;
  font-weight: 500;
}

.badge-success {
  background: emerald-100;
  color: emerald-700;
}

.badge-error {
  background: red-100;
  color: red-700;
}

.badge-neutral {
  background: slate-100;
  color: slate-600;
}
```

#### Code Block

```css
.code-block {
  background: slate-900;
  color: slate-100;
  font-family: JetBrains Mono;
  font-size: 14px;
  line-height: 20px;
  padding: 16px;
  border-radius: 8px;
  overflow-x: auto;
}

/* 带行号 */
.code-block-numbered {
  padding-left: 48px;
  /* 行号在左侧，灰色 */
}

/* 可复制 */
.code-block-copyable {
  position: relative;
  /* Copy 按钮在右上角 */
}
```

#### Toast

```css
.toast {
  position: fixed;
  bottom: 24px;
  right: 24px;
  padding: 16px 24px;
  border-radius: 12px;
  box-shadow: elevation-4;
  animation: slide-in-right 200ms;
}

.toast-success {
  background: emerald-600;
  color: white;
}

.toast-error {
  background: red-600;
  color: white;
}

.toast-info {
  background: slate-800;
  color: white;
}
```

### 7.2 组合组件

#### Endpoint Selector

```
┌─────────────────────────────────────────┐
│ https://whdbg.io/hook/abc123      [▼] │
│                                   [📋] │
└─────────────────────────────────────────┘

点击下拉:
┌─────────────────────────────────────────┐
│ ○ Production (Stripe)                   │
│ ● Testing (GitHub)        <-- selected  │
│ ○ Local Dev                             │
│ ───────────────────────────────         │
│ + Create New Endpoint                   │
└─────────────────────────────────────────┘
```

#### Webhook List Item

```
┌─────────────────────────────────────────┐
│ ● 2 minutes ago                         │
│ POST /hook/abc123                       │
│ [Stripe]                    200 OK      │
└─────────────────────────────────────────┘

- 实心圆点: 新/未读
- 来源 Badge: 自动检测
- 状态码: 颜色编码
- Hover: 整体背景变化
```

#### Tab Panel

```
┌─────────────────────────────────────────┐
│ [Headers] [Body] [Info]                 │
│ ──────────────────────────────────────  │
│                                         │
│ Tab content goes here                   │
│                                         │
└─────────────────────────────────────────┘

- 激活 tab: 底部 2px indigo-600
- 未激活: 无下划线，文字 slate-600
- Hover: 文字 slate-900
```

#### Replay Panel

```
┌─────────────────────────────────────────┐
│ Replay to:                              │
│ ┌─────────────────────────────────────┐ │
│ │ http://localhost:3000            [▼]│ │
│ └─────────────────────────────────────┘ │
│                                         │
│ ┌─────────────────────────────────────┐ │
│ │  🔄 Replay                          │ │
│ └─────────────────────────────────────┘ │
│                                         │
│ ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ │
│                                         │
│ Last result: 200 OK (45ms)              │
│ Response body collapsed                 │
└─────────────────────────────────────────┘
```

#### Empty State

```
        ┌───────────┐
        │   (📥)    │
        └───────────┘

      No webhooks yet

Send a webhook to your endpoint:

┌─────────────────────────────────────────┐
│ https://whdbg.io/hook/abc123     [Copy] │
└─────────────────────────────────────────┘

    Quick setup guides:
    [Stripe] [GitHub] [Shopify]
```

---

## 八、交互设计

### 8.1 关键交互点

#### 1. 一键复制 URL

```
Trigger: 点击 Copy 按钮
Animation: 按钮图标变勾号 + 文字 "Copied!"
Duration: 1500ms 后恢复
Sound: 无（尊重开发者环境）
```

#### 2. 新 Webhook 到达

```
Trigger: SSE/WebSocket 推送新数据
Animation:
  - 新 item 从顶部滑入 (translateY -20px → 0, opacity 0 → 1)
  - 持续时间: 200ms
  - easing: ease-out
  - 实心圆点闪烁 2 次

Sound: 可选的轻微提示音（用户可关闭）
```

#### 3. 列表项选中

```
Trigger: 点击列表项
Animation:
  - 背景色变化: white → indigo-50
  - 右侧详情面板内容更新
  - 淡入淡出: 150ms
```

#### 4. Replay 执行

```
Trigger: 点击 Replay 按钮
Animation:
  - 按钮显示 spinner + "Replaying..."
  - 完成后显示结果面板展开
  - 成功: 绿色背景滑入
  - 失败: 红色背景滑入
Duration: 200ms 展开
```

#### 5. 搜索

```
Trigger: 输入搜索词
Behavior:
  - 防抖: 300ms
  - 显示搜索中 skeleton
  - 结果以列表项形式展示
  - 无结果: 显示 "No results found"

快捷键: ⌘K 聚焦搜索框
```

#### 6. 代码折叠

```
Trigger: 点击展开/折叠图标
Animation:
  - 高度变化 + 透明度
  - Duration: 150ms
  - Easing: ease-in-out
```

### 8.2 Loading States

```
List Loading:
- 骨架屏 (Skeleton)
- 3-5 个占位项
- 灰色脉冲动画

Detail Loading:
- 内容区骨架
- Tabs 可交互但内容为骨架

Replay Loading:
- 按钮 spinner
- 禁用重复点击
```

### 8.3 Error States

```
Network Error:
- Toast: "Network error. Please check your connection."
- 重试按钮

Replay Error:
- 内联错误面板
- 显示具体错误信息
- 重试按钮

Generic Error:
- 友好错误页面
- 联系支持链接
```

---

## 九、响应式设计

### 9.1 断点

```
sm:  640px   手机横屏
md:  768px   平板竖屏
lg:  1024px  平板横屏 / 小笔记本
xl:  1280px  桌面
2xl: 1536px  大屏
```

### 9.2 布局变化

#### Landing Page

```
Mobile (< 768px):
- 单列布局
- Hero 文字居中
- Feature cards 全宽
- Pricing cards 垂直堆叠
- 隐藏某些装饰元素

Tablet (768px - 1024px):
- 两列 feature grid
- Pricing 仍垂直堆叠

Desktop (> 1024px):
- 完整布局
- 三列 pricing
```

#### Dashboard

```
Mobile (< 768px):
- 隐藏 Sidebar，使用汉堡菜单
- 列表全屏
- 详情使用 Bottom Sheet (从底部滑入)
- URL 显示在顶部，可折叠

Tablet (768px - 1024px):
- Sidebar 可收起为图标
- 列表 40%，详情 60%

Desktop (> 1024px):
- 完整 Sidebar
- 列表 + 详情分栏
```

### 9.3 触摸优化

```
- 最小触摸目标: 44x44px
- 按钮间距: 8px
- 列表项高度: 72px（易点击）
- 滑动手势:
  - 左滑删除（P1）
  - 右滑分享（P1）
```

---

## 十、无障碍性

### 10.1 颜色对比度

```
文字对比度（WCAG AA）:
- 主文字 (slate-900 on white): 15.5:1 ✓
- 次文字 (slate-600 on white): 4.8:1 ✓
- 禁用文字 (slate-400 on white): 3.1:1 ⚠️ (仅用于装饰)

交互元素:
- 链接: indigo-600 on white: 4.8:1 ✓
- 按钮: 白色文字 on indigo-600: 4.9:1 ✓
```

### 10.2 键盘导航

```
全局快捷键:
- ⌘K: 聚焦搜索
- ⌘C: 复制当前选中 URL
- ←/→: 切换 Tabs
- ↑/↓: 列表导航
- Enter: 选中/展开
- Escape: 关闭模态框/取消选择
```

### 10.3 Screen Reader

```
- 所有图片有 alt 文字
- 图标按钮有 aria-label
- 状态变化有 aria-live
- Tab 列表有正确的 role="tablist"
- 表单有正确的 label 关联
```

---

## 十一、动效规范

### 11.1 动效时机

| 类型 | 持续时间 | Easing | 场景 |
|------|----------|--------|------|
| 微交互 | 100-150ms | ease-out | 按钮点击、图标切换 |
| 状态变化 | 150-200ms | ease-in-out | 选中、展开、折叠 |
| 入场动画 | 200-300ms | ease-out | 新元素添加、模态框 |
| 退出动画 | 100-150ms | ease-in | 元素移除 |
| 页面过渡 | 300-400ms | ease-in-out | 路由切换 |

### 11.2 性能预算

```
- 首屏加载: < 1.5s
- 交互响应: < 100ms
- 动画帧率: 60fps (16.67ms/frame)
- 最大动画同时: 3 个
```

---

## 十二、图标系统

### 12.1 图标库

推荐使用 [Lucide Icons](https://lucide.dev/) 或 [Heroicons](https://heroicons.com/)

```
常用图标:
- 复制: copy
- 搜索: search
- 设置: settings
- 用户: user
- 关闭: x
- 箭头: chevron-down, chevron-right
- 状态: check, alert-circle, info
- 操作: play (replay), share-2
- 代码: code, terminal
- 时间: clock
```

### 12.2 图标样式

```
尺寸:
- sm: 16px
- md: 20px (默认)
- lg: 24px

描边:
- stroke-width: 2
- 颜色继承父元素 color

对齐:
- 与文字垂直居中
- 与文字间距: 8px
```

---

## 十三、Tailwind 配置建议

```javascript
// tailwind.config.js
module.exports = {
  content: ['./src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        // 使用 Tailwind 默认 indigo 和 slate
        // 如需自定义可在这里覆盖
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
        mono: ['JetBrains Mono', 'Menlo', 'monospace'],
      },
      spacing: {
        // 基于 4px/8px 网格已内置
      },
      boxShadow: {
        'elevation-1': '0 1px 2px 0 rgb(0 0 0 / 0.05)',
        'elevation-2': '0 4px 6px -1px rgb(0 0 0 / 0.07)',
        'elevation-3': '0 10px 15px -3px rgb(0 0 0 / 0.10)',
        'elevation-4': '0 20px 25px -5px rgb(0 0 0 / 0.15)',
      },
      animation: {
        'slide-in': 'slideIn 200ms ease-out',
        'fade-in': 'fadeIn 150ms ease-in-out',
        'pulse-slow': 'pulse 2s cubic-bezier(0.4, 0, 0.6, 1) infinite',
      },
      keyframes: {
        slideIn: {
          '0%': { transform: 'translateY(-10px)', opacity: '0' },
          '100%': { transform: 'translateY(0)', opacity: '1' },
        },
        fadeIn: {
          '0%': { opacity: '0' },
          '100%': { opacity: '1' },
        },
      },
    },
  },
  plugins: [
    // 可选: @tailwindcss/forms, @tailwindcss/typography
  ],
}
```

---

## 十四、实现优先级

### Phase 1 (MVP 必须实现)

1. Landing Page Hero + Pricing
2. Dashboard 基础布局 (Sidebar + List + Detail)
3. Webhook List + Detail Panel
4. Replay 功能
5. Search 功能
6. Copy URL 功能

### Phase 2 (第一版迭代)

1. Landing Page 完整内容
2. 多端点支持
3. 分享链接
4. 签名验证显示
5. Onboarding Modal

### Phase 3 (体验优化)

1. 骨架屏 Loading
2. 新 Webhook 入场动画
3. 键盘快捷键
4. 移动端优化

---

## 十五、设计审查清单

发布前检查:

- [ ] 所有文字对比度 >= 4.5:1
- [ ] 所有交互元素最小 44x44px
- [ ] 键盘可完整导航
- [ ] 移动端触摸友好
- [ ] Loading 状态完整
- [ ] Error 状态友好
- [ ] 空状态有引导
- [ ] 关键操作有反馈
- [ ] 动画流畅不卡顿
- [ ] 图标含义清晰
- [ ] 代码块可滚动/复制
- [ ] 搜索响应 < 1s

---

*Design v1 by ui-duarte*
*"Design is not just what it looks like. Design is how it works."*
