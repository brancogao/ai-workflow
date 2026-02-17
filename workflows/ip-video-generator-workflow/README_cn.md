<div align="center">

# 🎥 IP 视频生成器工作流

### **您的 AI 驱动视频内容创作团队**

[← 返回 AI Workflow](../../README_cn.md)

简体中文 | [English](./README.md)

</div>

---

## 🎯 适用人群

- **IP 创作者** - 围绕知识产权构建视频内容
- **内容营销人员** - 创建品牌视频系列
- **动画工作室** - 生成视频概念和脚本
- **角色设计师** - 开发 IP 驱动的叙事内容

---

## ⚡ 快速安装

```bash
# 一键安装所有 5 个技能
npx add-skill nicepkg/ai-workflow/workflows/ip-video-generator-workflow

# 或安装特定技能
npx add-skill nicepkg/ai-workflow/workflows/ip-video-generator-workflow --skill video-script-writer
```

---

## 📦 包含技能 (5)

### 1️⃣ 内容研究与规划
| 技能 | 功能 |
|:-----|:-----|
| `content-research` | 研究 topic 并提供 AI 可搜索的引用 |

### 2️⃣ 脚本与钩子
| 技能 | 功能 |
|:-----|:-----|
| `video-script-writer` | 撰写引人入胜的结构化视频脚本 |
| `video-hook-generator` | 创建病毒式开头钩子（前 3 秒） |

### 3️⃣ 视觉规划
| 技能 | 功能 |
|:-----|:-----|
| `thumbnail-concept-generator` | 生成缩略图概念和视觉简报 |

### 4️⃣ 多平台分发
| 技能 | 功能 |
|:-----|:-----|
| `social-repurposer` | 跨平台适配内容 |

---

## 🔄 完整流程（4 个阶段）

```
阶段 1: 研究
└── content-research → 深度主题研究并提供引用

阶段 2: 脚本创作
├── video-script-writer → 包含钩子、正文、CTA 的完整脚本
└── video-hook-generator → 让人停止滚动的开头

阶段 3: 视觉规划
└── thumbnail-concept-generator → 缩略图的视觉概念

阶段 4: 分发
└── social-repurposer → 多平台内容适配
```

---

## 💡 示例工作流

### 场景 1：创建新的 IP 视频系列

**提示词 1（研究）：**
```
使用 content-research 研究"新手可持续生活"主题。
找到趋势角度、专家意见和最新统计数据。
```

**提示词 2（脚本）：**
```
基于研究结果，使用 video-script-writer 为我们的"Eco-Warriors"IP 系列
撰写一个 10 分钟的视频脚本。目标受众：环保意识强烈的千禧一代。
```

**提示词 3（钩子）：**
```
使用 video-hook-generator 为此视频生成 5 个病毒式开头钩子。
每个钩子应少于 3 秒并能立即引发好奇心。
```

**提示词 4（视觉）：**
```
使用 thumbnail-concept-generator 为此视频创建 3 个缩略图概念。
在每个设计中包含我们的 IP 角色"Eco the Elephant"。
```

**提示词 5（分发）：**
```
使用 social-repurposer 将此视频内容适配为 Instagram Reels 和 TikTok 脚本。
保持核心信息但针对每个平台进行优化。
```

### 场景 2：教育 IP 内容

**提示词 1：**
```
使用 content-research 研究"青少年金融素养"。
重点关注可操作的技巧和真实案例。
```

**提示词 2：**
```
使用 video-script-writer 为我们的"Money Masters"IP 系列撰写
教授预算基础的视频脚本。包含我们的角色"Penny the Pig"。
```

**提示词 3：**
```
使用 video-hook-generator 生成挑战常见金钱误解的引人注目的钩子。
```

**提示词 4：**
```
使用 thumbnail-concept-generator 设计展示转变（学习前后）的缩略图概念。
```

**提示词 5：**
```
使用 social-repurposer 创建此内容的 LinkedIn 和 Twitter 线程版本
用于 B2B 分发。
```

---

## 🔗 技能组合

| 目标 | 技能链 |
|:-----|:-------|
| **新 IP 视频** | content-research → video-script-writer → video-hook-generator → thumbnail-concept-generator |
| **多平台发布** | video-script-writer → social-repurposer（所有平台） |
| **快速制作** | video-hook-generator → video-script-writer → thumbnail-concept-generator |
| **研究优先** | content-research → video-script-writer → social-repurposer |

---

## 📄 许可证

MIT © [nicepkg](https://github.com/nicepkg)
