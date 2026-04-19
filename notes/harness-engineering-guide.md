---
article_id: OBA-kceh0gww
tags: [open-source, harness-engineering, harness-engineering-guide.md, react, typescript, ai-agent]
type: tutorial
updated_at: 2026-04-03
---

# Harness Engineering 实操指南

> 从零开始，为你的项目构建 AI Agent 友好的工作环境。跟着做就行，不需要任何前置知识。

## 目录

1. [基础概念：什么是 Harness Engineering？](#一基础概念)
2. [准备工作](#二准备工作)
3. [步骤一：创建 AGENTS.md（5 分钟）](#三步骤一创建-agentsmd)
4. [步骤二：构建 docs/ 知识库（30 分钟）](#四步骤二构建-docs-知识库)
5. [步骤三：嵌入源码上下文（15 分钟）](#五步骤三嵌入源码上下文)
6. [步骤四：添加约束系统（20 分钟）](#六步骤四添加约束系统)
7. [步骤五：设置进度跟踪（10 分钟）](#七步骤五设置进度跟踪)
8. [步骤六：建立评估反馈（15 分钟）](#八步骤六建立评估反馈)
9. [步骤七：创建诊断手册（10 分钟）](#九步骤七创建诊断手册)
10. [日常维护指南](#十日常维护指南)
11. [常见问题](#十一常见问题)
12. [参考资料](#十二参考资料)

---

## 一、基础概念

### 什么是 Harness Engineering？

**一句话理解**：Harness 就是给 AI Agent 打造的工作环境。

**类比**：想象你雇了一个远程开发者。你需要给他什么？

| 他需要的 | 对应的 Harness 组件 | 文件 |
|---------|-------------------|------|
| 入职手册（项目是啥、怎么跑） | AGENTS.md | 项目根目录 |
| 详细文档（架构、API、规范） | docs/ 知识库 | docs/ 目录 |
| CI 自动检查（代码质量） | 约束系统 | .eslintrc, tsconfig.json |
| Code Review（检查产出） | 评估系统 | 评估脚本 |
| 项目管理（进度、阻塞项） | 进度跟踪 | progress.md |
| 问题排查手册 | 诊断映射 | docs/diagnosis.md |

### 核心原则

> **从简单开始，按需增加复杂度。** 每个 Harness 组件都是在说「模型自己做不到这件事」。

---

## 二、准备工作

### 2.1 你需要什么

- 一个代码项目（任何语言都行）
- 一个 AI Agent 工具（Claude Code、Cursor、Copilot 等）
- 一个文本编辑器

### 2.2 评估当前状态

先回答这些问题，帮你决定从哪里开始：

| 问题 | 是 | 否 |
|------|-----|-----|
| 有 README.md 吗？ | → 可以跳到步骤一升级 | → 先写 README.md |
| 有 linter 配置吗？ | → 步骤四可以增强 | → 步骤四从零开始 |
| 有 TypeScript 吗？ | → 步骤四可以加类型约束 | → 用其他语言的工具 |
| 用过 AI Agent 吗？ | → 可以跳过概念部分 | → 跟着做就行 |

---

## 三、步骤一：创建 AGENTS.md（5 分钟）

### 3.1 为什么需要 AGENTS.md？

AGENTS.md 是 AI Agent 的「入口文件」。它告诉 Agent：
- 这个项目是什么
- 怎么启动项目
- 去哪找更详细的信息

**关键**：它是「目录」不是「全书」，只放最关键的信息。

### 3.2 创建文件

在**项目根目录**创建 `AGENTS.md`，按以下模板填写：

```markdown
# {你的项目名称}

> 一句话描述这个项目是做什么的

## Quick Start

启动项目的命令（不超过 3 个）：

# 安装依赖
npm install

# 启动开发服务器
npm run dev

# 运行测试
npm test

## Architecture Overview

用 2-3 句话描述系统架构：
- 前端：React + TypeScript
- 后端：Node.js + Express
- 数据库：PostgreSQL + Prisma ORM

详细架构见 docs/architecture.md

## Key Conventions

5-10 条 Agent 必须遵守的规则：

1. 所有新组件使用 TypeScript strict 模式
2. 遵循现有的目录结构模式
3. 每个函数必须有返回类型注解
4. API 端点遵循 RESTful 规范
5. 测试文件放在对应模块的 __tests__/ 目录下
6. 提交信息使用 conventional commits 格式

## Documentation Map

| 需要了解... | 去看这个文件 |
|------------|-------------|
| 系统架构 | docs/architecture.md |
| 编码规范 | docs/conventions.md |
| API 文档 | docs/api.md |
| 数据模型 | docs/data-model.md |
| 测试策略 | docs/testing.md |
```

### 3.3 检查点

```bash
# 确认文件已创建
ls -la AGENTS.md

# 确认内容格式正确
head -5 AGENTS.md
```

---

## 四、步骤二：构建 docs/ 知识库（30 分钟）

### 4.1 为什么需要 docs/？

AGENTS.md 只是指引，真正的详细信息在 docs/ 里。这是 Agent 的知识库。

### 4.2 创建目录结构

```bash
# 创建 docs 目录
mkdir -p docs/decisions
```

目标结构：
```
docs/
├── architecture.md      # 系统架构
├── conventions.md       # 编码规范
├── api.md              # API 契约
├── data-model.md       # 数据模型
├── testing.md          # 测试策略
└── decisions/          # 架构决策记录（ADR）
    └── 001-use-prisma.md
```

### 4.3 创建 architecture.md

```markdown
# 系统架构

## 整体架构

描述你的系统架构，包括：
- 技术栈
- 模块划分
- 数据流向
- 外部依赖

## 目录结构说明

src/
├── components/    # UI 组件（按功能分组）
├── services/      # 业务逻辑层
├── models/        # 数据模型
├── utils/         # 工具函数
└── __tests__/     # 测试文件

## 关键模块说明

| 模块 | 路径 | 职责 |
|------|------|------|
| 认证 | src/auth/ | 用户登录、JWT 管理 |
| API | src/api/ | REST API 端点 |
| 数据库 | src/models/ | 数据模型和迁移 |
```

### 4.4 创建 conventions.md

```markdown
# 编码规范

## 命名约定

| 类型 | 规则 | 示例 |
|------|------|------|
| 文件 | kebab-case | user-service.ts |
| 组件 | PascalCase | UserButton.tsx |
| 函数 | camelCase | getUserById |
| 常量 | UPPER_SNAKE | MAX_RETRY_COUNT |

## 代码风格

- 使用 2 空格缩进
- 单引号
- 末尾无分号
- 每行不超过 100 字符

## 提交规范

格式：type(scope): description

类型：
- feat: 新功能
- fix: 修复
- refactor: 重构
- docs: 文档
- test: 测试
```

### 4.5 检查点

```bash
# 确认文件结构
find docs/ -type f

# 至少应该有 architecture.md 和 conventions.md
```

---

## 五、步骤三：嵌入源码上下文（15 分钟）

### 5.1 为什么需要 DESIGN_NOTES.md？

当 Agent 在某个目录下工作时，它需要知道这个模块的特殊规则和设计决策。

### 5.2 在关键目录创建 DESIGN_NOTES.md

```bash
# 在你认为 Agent 会经常修改的目录中创建
# 例如认证模块、API 模块等
```

模板：

```markdown
# {模块名} 设计说明

## 设计原则

1. 原则 1
2. 原则 2

## 已知约束

- 约束 1
- 约束 2

## 依赖关系

- 依赖模块 A 做什么
- 被模块 B 依赖做什么

## 注意事项

- 不要修改 xxx，因为...
- 修改 yyy 时需要同步更新 zzz
```

### 5.3 实际示例

```markdown
# src/auth/DESIGN_NOTES.md

## 认证设计原则

1. 使用 JWT + 刷新令牌机制
2. 访问令牌有效期 15 分钟
3. 刷新令牌有效期 7 天
4. 所有令牌存储在 httpOnly cookie 中

## 已知约束

- 密码必须使用 bcrypt 加密（saltRounds: 12）
- 登录失败 5 次后锁定 30 分钟
- 每次修改认证逻辑必须更新对应的测试

## 不要做

- 不要在客户端存储敏感令牌
- 不要使用 localStorage 存储认证信息
- 不要跳过 rateLimit 中间件
```

### 5.4 检查点

```bash
# 找到所有 DESIGN_NOTES.md
find . -name "DESIGN_NOTES.md" -type f
```

---

## 六、步骤四：添加约束系统（20 分钟）

### 6.1 为什么需要约束？

约束让 Agent 在错误路径上「快速失败」。与其事后修复，不如事前阻止。

### 6.2 添加 Linter 规则（以 ESLint 为例）

```bash
# 如果还没有 ESLint
npm install --save-dev eslint

# 初始化配置
npx eslint --init
```

在 `.eslintrc.js` 中添加架构约束：

```javascript
module.exports = {
  extends: ['eslint:recommended'],
  rules: {
    // 架构层级约束：UI 不能直接导入数据层
    'no-restricted-imports': ['error', {
      patterns: [
        {
          group: ['../models/*', '../data/*'],
          message: 'UI 组件不能直接导入数据层。请通过 service 层访问。'
        }
      ]
    }]
  }
}
```

### 6.3 添加类型系统约束（如果用 TypeScript）

在 `tsconfig.json` 中：

```json
{
  "compilerOptions": {
    "strict": true,
    "noImplicitAny": true,
    "strictNullChecks": true,
    "noUncheckedIndexedAccess": true
  }
}
```

### 6.4 在 AGENTS.md 中添加权限声明

在 Key Conventions 部分追加：

```markdown
## Agent Permissions

### 允许的操作
- 创建/修改 src/ 中的文件
- 运行测试和 linter
- 安装开发依赖
- 创建 Git 分支

### 禁止的操作（需要人工审批）
- 修改 CI/CD 配置
- 删除测试文件
- 推送到 main/master 分支
- 修改 .env 文件中的真实凭据
```

### 6.5 检查点

```bash
# 验证 linter 工作正常
npx eslint src/ --max-warnings 0

# 验证类型检查（TypeScript 项目）
npx tsc --noEmit
```

---

## 七、步骤五：设置进度跟踪（10 分钟）

### 7.1 为什么需要进度跟踪？

长时间任务中，Agent 会话可能会中断。进度文件确保 Agent 任何时候都能了解「做到哪了」。

### 7.2 创建 progress.md

在项目根目录创建：

```markdown
# 项目进度

> 最后更新: 2026-04-02

## 当前状态

简要描述当前在做什么。

## 已完成

- [x] 功能 A (commit: abc123)
- [x] 功能 B (commit: def456)

## 进行中

- [ ] 功能 C — 描述当前进展和待完成事项

## 待完成

- [ ] 功能 D
- [ ] 功能 E

## 阻塞项

- 阻塞描述（已通知谁、等待什么）
```

### 7.3 检查点

```bash
# 确认文件已创建
cat progress.md
```

---

## 八、步骤六：建立评估反馈（15 分钟）

### 8.1 为什么需要评估？

「你无法衡量，就无法改进」。没有评估，你不知道 Agent 的表现是好是坏。

### 8.2 创建验证脚本

```bash
# 创建验证脚本
cat > scripts/verify.sh << 'EOF'
#!/bin/bash
set -e

echo "=== 运行类型检查 ==="
npx tsc --noEmit

echo "=== 运行 Linter ==="
npx eslint src/ --max-warnings 0

echo "=== 运行测试 ==="
npm test

echo "=== 验证应用启动 ==="
timeout 10 npm run dev || true

echo "=== 所有检查通过！ ==="
EOF

chmod +x scripts/verify.sh
```

### 8.3 在 AGENTS.md 中添加评估指引

```markdown
## 质量验证

每次完成功能后，运行以下验证：

# 完整验证
./scripts/verify.sh

# 或分步验证
npx tsc --noEmit    # 类型检查
npx eslint src/     # 代码风格
npm test            # 测试
```

### 8.4 定期运行 GC 检查

每周或重大变更后，让 Agent 检查代码库一致性：

```bash
# 让 Agent 扫描文档与代码的不一致
claude -p "扫描此代码库查找文档与实际代码的不一致性，报告差异"
```

### 8.5 检查点

```bash
# 运行验证脚本，确保它能正常工作
./scripts/verify.sh
```

---

## 九、步骤七：创建诊断手册（10 分钟）

### 9.1 为什么需要诊断？

当 Agent 出问题时，你需要快速定位是 Harness 的哪个层缺失了。

### 9.2 创建诊断映射表

在 `docs/diagnosis.md` 中：

```markdown
# Agent 问题诊断手册

## 快速诊断表

| Agent 的问题 | 可能的 Harness 缺失 | 第一步修复 |
|-------------|-------------------|-----------|
| 总是犯同样的错误 | 缺少约束 | 添加 linter 规则或测试 |
| 不遵循编码规范 | 规范未记录或不可发现 | 在 docs/conventions.md 中记录 |
| 产生不一致的结果 | 缺少评估标准 | 添加验证脚本 |
| 做了不该做的事 | 缺少权限边界 | 在 AGENTS.md 中明确禁止 |
| 走捷径/质量差 | 缺少质量标准 | 添加验收标准 |
| 缺少全局视野 | 缺少架构上下文 | 更新 AGENTS.md 架构部分 |
| 重复已完成的工作 | 缺少进度跟踪 | 更新 progress.md |

## 诊断流程

1. **上下文层**：Agent 看到了正确的信息吗？→ 检查 AGENTS.md 和 docs/
2. **约束层**：有规则阻止这个错误吗？→ 检查 linter 和类型配置
3. **反馈层**：Agent 知道自己做错了吗？→ 检查评估脚本
4. **架构层**：模块划分合理吗？→ 检查 DESIGN_NOTES.md
5. **范围层**：任务定义清晰吗？→ 检查任务描述是否具体

## 最小修复原则

- 一次只改一个 Harness 层
- 改完后让 Agent 重新执行相同任务
- 验证效果后再决定是否改下一层
```

### 9.3 检查点

```bash
# 确认诊断手册已创建
cat docs/diagnosis.md | head -20
```

---

## 十、日常维护指南

### 10.1 「每错一条规则」实践

每当 Agent 犯了一个新错误：

1. 记录错误类型
2. 判断是哪个 Harness 层缺失
3. 添加对应的规则/文档/约束
4. 验证修复效果

```bash
# 示例：Agent 忘了处理错误边界
# 1. 记录：Agent 在 API 调用时没有 try-catch
# 2. 判断：缺少约束
# 3. 修复：在 .eslintrc.js 添加规则
# 4. 验证：下次 Agent 不会再犯
```

### 10.2 定期检查清单

| 频率 | 动作 |
|------|------|
| 每次使用 Agent | 更新 progress.md |
| 每天 | 检查 Agent 是否犯重复错误 |
| 每周 | 运行 GC 检查，更新文档一致性 |
| 每月 | 审查约束是否仍然必要（模型可能已改进） |

### 10.3 Harness 简化原则

当模型能力提升后，一些约束可能不再需要：

1. 列出所有约束
2. 逐个测试：移除约束后 Agent 是否仍能做好
3. 如果是 → 删除约束
4. 如果否 → 保留并记录原因

---

## 十一、常见问题

### Q1：我的项目很小，需要全部做吗？

**不需要。** 最小可用方案只需要：
1. AGENTS.md（5 分钟）
2. 一个 linter 配置（5 分钟）

其他的按需添加。

### Q2：Harness 对所有 AI Agent 都有效吗？

是的。无论是 Claude Code、Cursor、Copilot 还是其他 Agent，这套体系都适用。因为 Harness 本质是在项目文件中组织信息，不依赖具体工具。

### Q3：AGENTS.md 和 CLAUDE.md 有什么区别？

- **CLAUDE.md**：Claude Code 专用，每次会话自动加载
- **AGENTS.md**：通用格式，支持所有 Agent 工具

如果你的项目只用 Claude Code，可以合并为一个文件。

### Q4：如何判断 Harness 是否有效？

观察 Agent 的表现：
- 犯错频率是否下降？
- 是否还需要反复提醒同样的规则？
- 新会话中 Agent 是否能快速上手？

如果以上都改善，说明 Harness 有效。

### Q5：多 Agent 协作什么时候需要？

**从单一 Agent 开始。** 只有在以下情况才考虑多 Agent：
- 任务超出单 Agent 的上下文窗口
- 需要不同专业领域的知识
- 需要独立的生成和评估角色

---

## 十二、参考资料

- [harness-engineering 项目](https://github.com/10xChengTu/harness-engineering) — 本指南的源项目
- [Agent Skills 规范](https://agentskills.io) — 通用 Agent Skill 标准
- [vercel-labs/skills](https://github.com/vercel-labs/skills) — Skills 生态系统
- 本项目研究笔记：`notes/harness-engineering-full-system.md`
