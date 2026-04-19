---
article_id: OBA-q65jd6do
tags: [open-source, harness-engineering, RESEARCH-LOG.md, ai-agent, ai, git]
type: note
updated_at: 2026-04-03
---

# 研究日志

## 2026-04-02: Harness Engineering 完整体系研究

**研究主题**: Harness Engineering 完整体系研究

**研究问题**: 深入研究 harness-engineering 全部 7 个模块的设计模式和实践

**仓库**: [harness-engineering](https://github.com/10xChengTu/harness-engineering)

**研究模式**: Yolo（快速模式）

**并行研究**: 3 个 subagent 同时研究模块 1-2、3-4、5-7

**核心发现**:
- Harness = AI Agent 的操作系统，包含 7 层架构：项目设置、上下文工程、约束防护、多 Agent 架构、评估反馈、长时间任务、诊断
- 核心设计原则：从简单开始、按需增加复杂度、构建是为了删除
- 6 个可复用模式：分层路由、冲刺合约、每错一条规则、文件即记忆、地图导航、最小修复
- 关键洞察：Agent 表现差时，问题几乎总是在 Harness 层而非模型本身

**产出文件**:
- notes/harness-engineering-full-system.md（完整研究笔记）
- notes/harness-engineering-guide.md（实操指南 — 小白可执行）
- notes/harness-engineering-skill.md（可复用 Skill 模板）

**进度（持续更新）**:
- questions: 1
- notes: 1
- guides: 1
- skill templates: 1
- runnable skills: 0

---
