---
article_id: OBA-awyozrmw
tags: [open-source, harness-engineering, harness-engineering-full-system.md, ai-agent, ai, git]
type: learning
updated_at: 2026-04-03
---

# Harness Engineering 完整体系研究

> Harness = AI Agent 的操作系统。模型是 CPU，上下文窗口是 RAM，Harness 是 OS。

## 背景问题

深入研究 harness-engineering 项目全部 7 个模块的设计模式和实践，全面理解如何为 AI Agent 构建高效的工作基础设施。

## 一、核心概念

### 什么是 Harness Engineering？

**类比理解**：想象 AI Agent 是一个新入职的开发者。Harness 就是这个开发者的工作环境：
- **AGENTS.md** = 项目入职手册（告诉他项目是什么、去哪找资料）
- **docs/** = 知识库（详细的设计文档、规范）
- **约束系统** = CI/CD 和 linter（自动检查他的代码质量）
- **评估系统** = Code Review（定期检查他的产出质量）
- **诊断系统** = 问题排查手册（他出问题时的解决方案）

### 七层 Harness 架构

| 层级 | 名称 | 解决什么问题 | 关键文件 |
|------|------|-------------|---------|
| 1 | 项目设置 | Agent 不知道项目结构 | AGENTS.md、docs/ |
| 2 | 上下文工程 | Agent 看到错误的信息 | 渐进式披露、状态文件 |
| 3 | 约束防护 | Agent 犯重复错误 | Linter、类型系统、权限 |
| 4 | 多 Agent 架构 | 单 Agent 能力不足 | 协作协议、委托模式 |
| 5 | 评估反馈 | 不知道 Agent 表现如何 | 评估体系、GC Agent |
| 6 | 长时间任务 | 跨会话状态丢失 | 进度文件、Git 检查点 |
| 7 | 诊断 | Agent 表现差时排查 | 症状→根因映射 |

### 核心设计原则

1. **从简单开始，按需增加复杂度** — 每个 Harness 组件编码了一个「模型自己做不到」的假设
2. **压力测试这些假设** — 随着模型能力提升，旧约束可能不再需要
3. **构建是为了删除** — 好的 Harness 是临时的，不是永久的

## 二、模块 1：项目设置（Project Setup）

### 解决什么问题

Agent 第一次接触项目时，不知道：
- 这个项目是什么？
- 代码在哪？
- 怎么运行？
- 有什么规范？

### 核心实践

#### 2.1 创建 AGENTS.md — 信息路由表

**关键**：AGENTS.md 是「目录」不是「全书」，只指引不包含详细信息。

```markdown
# 项目名称

## Quick Start
<1-3 个启动命令>

## Architecture Overview
<2-3 句话描述 + 指向 docs/architecture.md>

## Key Conventions
<5-10 条必须遵守的关键规则>

## Documentation Map
<按主题指向 docs/ 文件>
```

#### 2.2 构建 docs/ 知识库

```
docs/
├── architecture.md      # 系统设计
├── conventions.md       # 编码规范
├── api.md              # API 契约
├── data-model.md       # 数据模型
├── testing.md          # 测试策略
└── decisions/          # 架构决策记录（ADR）
```

#### 2.3 嵌入源码上下文

在关键目录中放 `DESIGN_NOTES.md`，作为跨会话记忆：

```markdown
# src/auth/DESIGN_NOTES.md

## 认证设计原则
- 使用 JWT + 刷新令牌
- 所有端点必须通过 rateLimit 中间件
- 密码使用 bcrypt 加密
```

### 设计亮点

**分层路由模式**：
```
AGENTS.md（入口）→ docs/（详情）→ 源码 DESIGN_NOTES.md（即时上下文）
```

## 三、模块 2：上下文工程（Context Engineering）

### 解决什么问题

Agent 看到什么就决定做什么。如果上下文窗口被垃圾信息填满，Agent 就会做出糟糕的决策。

### 核心实践

#### 3.1 渐进式披露

```yaml
层次 1（永远可见）: AGENTS.md（~100 词）
层次 2（按需获取）: docs/ 架构文件（按需加载）
层次 3（即时应用）: 源码中的 DESIGN_NOTES.md
```

#### 3.2 提供地图而非手册

```bash
# ✅ 好的做法 — 提供地图
认证系统在 src/auth/，登录流程：login.ts → validate.ts → session.ts
限流中间件在 src/middleware/rateLimit.ts，请遵循其模式

# ❌ 坏的做法 — 提供手册
第 1 步：打开 src/auth/login.ts
第 2 步：找到 handleLogin 函数
第 3 步：添加限流...
```

#### 3.3 工作状态管理

```markdown
# progress.md
## Current State
- Feature X: 80% 完成，认证流程完成，UI 待做

## Completed
- [x] 数据库迁移
- [x] 用户 API 端点

## Blocked
- 需要外部服务 API 密钥（已向用户申请）
```

### 设计亮点

**从「指令式」到「导航式」**：告诉 Agent 系统结构，让它自主决定如何实现，而不是手把手教每一步。

## 四、模块 3：约束与防护（Constraints）

### 解决什么问题

没有约束的 Agent 会犯重复的错误。约束让 Agent 在错误路径上快速失败。

**核心理念**：「通过约束获得自由」— 更多规则 → 更多自主性。

### 核心实践

#### 4.1 架构层级强制执行

```javascript
// .eslintrc.js — 层级导入限制
module.exports = {
  rules: {
    'no-restricted-imports': ['error', {
      patterns: [
        { group: ['../repo/*'], message: 'UI 不能直接导入 repo，使用 service 层。' }
      ]
    }]
  }
}
```

**层级架构**：`Types → Config → Repo → Service → Runtime → UI`（每层只能从左侧层导入）

#### 4.2 类型系统防护

- **TypeScript strict mode**：构建时捕获类型不匹配
- **Zod/Valibot**：API 边界的运行时验证
- **类型化 ORM**：防止数据库模式漂移

**关键规则**：永不 suppress types — 禁止 `as any`、`@ts-ignore`、`@ts-expect-error`

#### 4.3 Agent 权限管理

```markdown
### Allowed（允许）
- 创建/修改 src/ 中的文件
- 运行测试
- 安装开发依赖
- 创建 Git 分支

### Forbidden（禁止）
- 修改 CI/CD 配置（需审批）
- 删除测试文件
- 推送到 main/master
- 修改含真实凭据的 .env
```

### 设计亮点

**「每错一条规则」原则**：每次 Agent 犯错，添加一条规则来永久防止此类错误。

## 五、模块 4：多 Agent 架构（Multi-Agent）

### 解决什么问题

单 Agent 面对复杂任务时能力不足，需要多个专业 Agent 协作。

**核心原则**：「从单一开始，遇到墙再拆分」。

### 核心实践

#### 5.1 五种协作模式

| 模式 | 适用场景 | 说明 |
|------|---------|------|
| Prompt Chaining | 有明确阶段的任务 | A 输出 → B 输入 → C 输入 |
| Routing | 需要分类型的任务 | 分类器将输入发送给专业 Agent |
| Parallelization | 独立子任务 | 多个 Agent 同时处理 |
| Orchestrator-Workers | 复杂协调任务 | 中央协调器委托给工作者 |
| Generator-Evaluator | 质量敏感任务 | 一个创造，另一个判断 |

#### 5.2 文件通信协议

```
.harness/
├── plan.md             # Planner 写，其他读
├── sprint-contract.md  # Generator + Evaluator 协商
├── eval-report.md      # Evaluator 写，Generator 读
└── handoff.md          # 当前 Agent 写给下一个
```

#### 5.3 冲刺合约模式

工作开始前，生成器和评估者就达成一致：

```typescript
interface SprintContract {
  deliverable: string;      // 将要构建什么
  verification: string;     // 如何验证
  qualityThreshold: number; // 质量阈值 (0-1)
  criteria: string[];       // 具体标准
}
```

#### 5.4 通信效率保障

**最多 3 次消息交换** — 防止 Agent 之间的无限循环：

| 标签 | 含义 |
|------|------|
| `[STATUS_REQUEST]` | 主管询问进度 |
| `[REVIEW_REQUEST]` | 工作者提交审核 |
| `[ACK]` | 确认收到 |
| `[ESCALATE]` | 工作者无法解决，需要升级 |

### 设计亮点

**详细委托模板**：

```markdown
# ❌ 错误
"Build the auth system"

# ✅ 正确
"Build JWT auth with: refresh tokens (7d expiry), httpOnly cookies,
/auth/login and /auth/refresh endpoints. Use bcrypt for passwords.
Follow patterns in src/auth/existing.ts"
```

## 六、模块 5：评估与反馈（Eval & Feedback）

### 解决什么问题

「你无法衡量，就无法改进」。没有评估体系，你不知道 Agent 的表现如何。

### 核心实践

#### 6.1 三层评估结构

```
任务（Task）→ 执行（Trial）→ 评分（Grader）
```

- **Task**：Agent 必须完成的任务
- **Trial**：一次任务执行尝试
- **Grader**：如何判断输出质量

#### 6.2 三种评分类型

| 类型 | 适用场景 | 示例 |
|------|---------|------|
| Code-based | 可编程验证 | 测试通过、lint 无错误 |
| Model-based | 需主观判断 | 代码可读性、架构合理性 |
| Human | 主观质量重要 | 用户体验、文案质量 |

#### 6.3 GC Agent（垃圾收集 Agent）

```bash
# 定期运行，清理代码库中的不一致
claude -p "扫描此代码库查找文档与实际代码的不一致性，报告差异"
```

### 设计亮点

**AI 检查 AI**：使用独立的评估 Agent 验证工作 Agent 的输出，避免自评偏差。

## 七、模块 6：长时间任务（Long-Running Tasks）

### 解决什么问题

跨会话任务面临两个核心问题：
- **上下文退化**：随着上下文填充，Agent 失去连贯性
- **状态丢失**：会话间所有不在磁盘上的状态都会被遗忘

### 核心实践

#### 7.1 初始化器 + 工作者模式

```
初始化器 Agent → 创建项目结构、进度文件、特性列表
工作者 Agent   → 读取进度，逐个实现特性，更新进度
```

#### 7.2 基于文件的进度跟踪

```markdown
# progress.md
更新时间: 2026-04-02T14:30:00Z

## 已完成
- [x] 用户认证 (commit: abc123)
- [x] 数据库架构 (commit: def456)

## 进行中
- [ ] 仪表板 UI — 布局完成，图表待实现

## 剩余
- [ ] 设置页面
- [ ] 导出功能
```

#### 7.3 Git 检查点系统

```bash
# 每个功能完成后
git add -A && git commit -m "feat(auth): 实现登录流程"

# 标记里程碑
git tag -a sprint-1-complete -m "Sprint 1: 认证 + 数据库架构"
```

#### 7.4 上下文管理策略

| 策略 | 说明 | 适用场景 |
|------|------|---------|
| 上下文重置 | 完全刷新，从进度文件恢复 | 严重退化时 |
| 上下文压缩 | 摘要压缩已用上下文 | 轻度退化时 |

### 设计亮点

**文件即记忆**：所有状态都持久化到文件，Agent 任何时候都能从文件中了解完整状态。

## 八、模块 7：诊断（Diagnosis）

### 解决什么问题

当 Agent 表现不好时，**问题几乎总是在 Harness 层，而不是模型本身**。

### 核心实践

#### 8.1 症状→根因映射表

| 用户抱怨 | Harness 缺失 | 修复方案 |
|---------|-------------|---------|
| "它总是犯同样的错误" | 缺少约束 | 添加 linter 规则 / 测试 |
| "它不遵循规范" | 规范未记录 | 在 docs/ 中记录规范 |
| "它产生不一致的结果" | 缺少评估 | 添加评估步骤 |
| "它做了不该做的事" | 缺少权限边界 | 明确禁止操作列表 |
| "它总是走捷径" | 缺少质量标准 | 添加验收标准 |
| "它缺少全局视野" | 缺少架构上下文 | 更新 AGENTS.md |

#### 8.2 分层诊断流程

```
1. 上下文层：Agent 看到了正确的信息吗？
2. 约束层：有规则阻止这个错误吗？
3. 反馈层：Agent 知道自己做错了吗？
4. 架构层：模块划分合理吗？
5. 范围层：任务定义清晰吗？
```

#### 8.3 最小修复原则

- 缺少上下文 → 添加一个文档文件
- 缺少约束 → 添加一个 linter 规则
- 缺少反馈 → 添加一个验证步骤
- **一次只改一个，验证效果后再改下一个**

### 设计亮点

**Harness 即数据集**：每个 Agent 交互都是训练信号，持续收集错误案例来改进 Harness。

## 九、七层协同工作全景图

```
                    ┌─────────────────────────┐
                    │     AGENTS.md（入口）     │
                    │   项目概览 + 文档导航     │
                    └────────────┬────────────┘
                                 │
              ┌──────────────────┼──────────────────┐
              ▼                  ▼                  ▼
    ┌─────────────────┐ ┌───────────────┐ ┌─────────────────┐
    │  docs/ 知识库    │ │  约束系统      │ │  评估体系        │
    │  架构/规范/API   │ │  Linter/类型   │ │  评分/GC Agent   │
    └────────┬────────┘ └───────┬───────┘ └────────┬────────┘
             │                  │                  │
             ▼                  ▼                  ▼
    ┌─────────────────┐ ┌───────────────┐ ┌─────────────────┐
    │  源码上下文      │ │  多 Agent 协作  │ │  诊断系统        │
    │  DESIGN_NOTES   │ │  协议/委托     │ │  症状→根因       │
    └─────────────────┘ └───────────────┘ └─────────────────┘
                         ┌───────────────┐
                         │  长时间任务     │
                         │  进度/Git 检查点 │
                         └───────────────┘
```

### 反馈循环

```
评估发现问题 → 诊断根因 → 添加约束/上下文 → 验证效果 → 持续改进
```

## 十、可复用模式总结

### 1. 分层路由模式
```
入口文件 → 详情文档 → 即时上下文（源码内嵌）
```

### 2. 冲刺合约模式
工作前明确：做什么、怎么验证、质量标准

### 3. 「每错一条规则」模式
Agent 犯错 → 添加规则 → 永久防止

### 4. 文件即记忆模式
所有状态持久化到文件，不依赖内存

### 5. 地图导航模式
告诉 Agent「在哪」而非「怎么做」

### 6. 最小修复模式
一次只改一个 Harness 层，验证后再改下一个

## 十一、反模式清单

| 反模式 | 问题 | 正确做法 |
|--------|------|---------|
| 信息过载 | AGENTS.md 塞满所有内容 | 只放索引和关键信息 |
| 状态依赖内存 | 只在对话中记录状态 | 所有状态写入文件 |
| 过早多 Agent | 简单任务就拆分 | 单 Agent 够用就不拆 |
| 过度约束 | 约束限制创造力 | 只对已验证的失败添加 |
| 自我评估 | Agent 评估自己太宽松 | 使用独立评估器 |
| 硬编码路径 | 写死文件路径 | 提供模块位置和模式 |
| 一次性大改 | 同时改多个 Harness 层 | 逐层修复，逐一验证 |

## 十二、实施建议

### 分阶段路线图

1. **第一阶段（1 天）**：创建 AGENTS.md + 基础 docs/ + 基础 linter
2. **第二阶段（1 周）**：添加类型系统 + 设计笔记 + 进度文件
3. **第三阶段（持续）**：评估体系 + GC Agent + 诊断映射表
4. **第四阶段（按需）**：多 Agent 协作 + 长时间任务支持

### 关键成功因素

- **从高影响、低努力开始**：先加 AGENTS.md 和基本 linter
- **逐步构建评估**：从 20-50 个真实失败案例开始
- **保持规则简洁**：一条规则对应一个错误类型
- **定期简化**：模型改进后，移除不再需要的规则
- **持续记录**：每次 Agent 交互都是改进 Harness 的信号

## 关键代码位置

| 文件 | 说明 |
|------|------|
| `skills/harness-engineering/SKILL.md` | 主 Skill 定义，触发条件和工作流 |
| `references/01-project-setup.md` | 项目设置详细指南 |
| `references/02-context-engineering.md` | 上下文工程详细指南 |
| `references/03-constraints.md` | 约束系统详细指南 |
| `references/04-multi-agent.md` | 多 Agent 架构详细指南 |
| `references/05-eval-feedback.md` | 评估反馈详细指南 |
| `references/06-long-running.md` | 长时间任务详细指南 |
| `references/07-diagnosis.md` | 诊断系统详细指南 |
