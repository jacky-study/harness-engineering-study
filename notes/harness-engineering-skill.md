---
article_id: OBA-dnp6f052
tags: [open-source, harness-engineering, harness-engineering-skill.md, ai-agent, ai, claude]
type: reference
updated_at: 2026-04-03
---

# Harness Engineering Skill 模板

> 这是一个可复用的 Skill 模板，可直接用于为任何项目构建 AI Agent 友好的 Harness 层。

---

name: harness-setup
description: 为项目设置和改进 Harness Engineering 基础设施（AGENTS.md、docs/、lint 规则、评估系统、项目级 prompt engineering），让 AI Agent 在代码库上高效工作。触发条件：新建项目设置、创建 AGENTS.md/CLAUDE.md、Agent 质量问题诊断、改善 Agent 工作效果。
---

# Harness Setup Skill

为项目构建 AI Agent 友好的工作环境。Harness = AI Agent 的操作系统。

## 核心原则

1. **从简单开始，按需增加复杂度**
2. **每个组件编码一个「模型做不到」的假设**
3. **构建是为了删除** — 当模型改进后移除不再需要的约束

## 触发场景

| 用户说... | 执行动作 |
|-----------|---------|
| "为这个项目设置 AI Agent 环境" | 完整 Harness 设置 |
| "创建 AGENTS.md" | 生成入口文件 + docs 结构 |
| "Agent 总是忽略规范" | 诊断 Harness 缺失，不是模型问题 |
| "为什么它总是做错 X？" | 识别根因，添加修复 |
| "让 Agent 在这个项目上工作得更好" | 评估并渐进改进 Harness |

## 工作流程

### 阶段 1：评估（Assess）

在开始之前，了解项目状态：

```markdown
## 评估清单

- [ ] 项目类型和技术栈
- [ ] 团队规模和使用方式
- [ ] 现有 Harness 组件（AGENTS.md? docs/? linter?）
- [ ] Agent 当前表现和主要问题
- [ ] 上下文窗口约束
```

### 阶段 2：项目设置（Setup）

按以下顺序创建 Harness 文件：

#### 2.1 创建 AGENTS.md

```markdown
# {项目名称}

> 一句话描述

## Quick Start
<1-3 个启动命令>

## Architecture Overview
<2-3 句话 + 指向 docs/architecture.md>

## Key Conventions
<5-10 条关键规则>

## Documentation Map
<按主题指向 docs/ 文件>

## Agent Permissions
### Allowed
- 创建/修改 src/ 文件
- 运行测试
### Forbidden
- 修改 CI/CD（需审批）
- 推送到 main
```

#### 2.2 创建 docs/ 知识库

```
docs/
├── architecture.md
├── conventions.md
├── api.md
├── data-model.md
├── testing.md
└── decisions/
```

#### 2.3 嵌入源码上下文

在关键目录创建 `DESIGN_NOTES.md`。

### 阶段 3：约束系统（Constraints）

#### 3.1 架构层级约束

```javascript
// .eslintrc.js
'no-restricted-imports': ['error', {
  patterns: [{
    group: ['../restricted-path/*'],
    message: '描述为什么不能导入'
  }]
}]
```

#### 3.2 类型约束

```json
// tsconfig.json
{
  "compilerOptions": {
    "strict": true,
    "noImplicitAny": true,
    "strictNullChecks": true
  }
}
```

#### 3.3 Agent 权限声明

在 AGENTS.md 中明确允许和禁止的操作。

### 阶段 4：评估与反馈（Eval）

#### 4.1 验证脚本

```bash
#!/bin/bash
set -e
echo "=== 类型检查 ===" && npx tsc --noEmit
echo "=== Linter ===" && npx eslint src/ --max-warnings 0
echo "=== 测试 ===" && npm test
echo "=== 全部通过 ==="
```

#### 4.2 质量标准

在 AGENTS.md 中声明每次完成功能后必须运行的验证。

### 阶段 5：诊断系统（Diagnosis）

#### 5.1 症状→根因映射表

```markdown
| Agent 问题 | Harness 缺失 | 修复 |
|-----------|-------------|------|
| 犯重复错误 | 缺少约束 | 添加 linter 规则 |
| 不遵循规范 | 规范未记录 | 写入 docs/ |
| 不一致结果 | 缺少评估 | 添加验证步骤 |
| 做不该做的 | 缺少权限 | 明确禁止列表 |
```

#### 5.2 最小修复原则

一次只改一层，验证后再改下一层。

## Harness 层级速查

| 层级 | 组件 | 参考文档 |
|------|------|---------|
| 项目设置 | AGENTS.md, docs/ | 01-project-setup |
| 上下文工程 | 渐进式披露, DESIGN_NOTES | 02-context-engineering |
| 约束防护 | Linter, 类型系统, 权限 | 03-constraints |
| 多 Agent | 协作协议, 冲刺合约 | 04-multi-agent |
| 评估反馈 | 验证脚本, GC Agent | 05-eval-feedback |
| 长时间任务 | progress.md, Git 检查点 | 06-long-running |
| 诊断 | 症状映射, 最小修复 | 07-diagnosis |

## 可复用模式

### 模式 1：分层路由
```
AGENTS.md（入口 ~100 词）→ docs/（详情）→ DESIGN_NOTES.md（即时）
```

### 模式 2：冲刺合约
工作前明确：做什么、怎么验证、质量标准。

### 模式 3：每错一条规则
Agent 犯错 → 识别 Harness 缺失 → 添加规则 → 永久防止。

### 模式 4：文件即记忆
所有状态写入文件（progress.md），不依赖会话内存。

### 模式 5：地图导航
告诉 Agent「模块在哪、有什么模式」，而非「一步步怎么做」。

### 模式 6：最小修复
诊断问题时，一次只改一个 Harness 层，验证效果后再继续。

## 反模式警告

| 反模式 | 正确做法 |
|--------|---------|
| AGENTS.md 塞满所有内容 | 只放索引，详情在 docs/ |
| 状态只存内存 | 所有状态写入文件 |
| 简单任务就拆多 Agent | 单 Agent 够用就不拆 |
| 约束过多限制创造力 | 只对已验证的失败添加 |
| Agent 自己评估自己 | 使用独立评估器 |
| 硬编码文件路径 | 提供模块位置和模式 |
| 同时改多个 Harness 层 | 逐层修复，逐一验证 |

## 自更新协议

当在使用过程中发现新的 Harness 模式：

1. 识别模式属于哪个层级
2. 记录：解决什么问题、何时使用、如何实施
3. 保持简洁 — 只要模式本身，不要冗余描述

## 实施路线图

| 阶段 | 时间 | 内容 |
|------|------|------|
| 1 | 1 天 | AGENTS.md + 基础 docs/ + linter |
| 2 | 1 周 | 类型约束 + DESIGN_NOTES + progress.md |
| 3 | 持续 | 评估体系 + GC 检查 + 诊断映射 |
| 4 | 按需 | 多 Agent 协作 + 长时间任务支持 |
