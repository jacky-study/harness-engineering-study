# harness-engineering-study

> 研究项目：[10xChengTu/harness-engineering](https://github.com/10xChengTu/harness-engineering)

## 项目简介

harness-engineering 是一个 Agent Skill 项目，教 AI Agent 如何构建「Harness Engineering」——让 AI Agent 在代码库上高效工作的基础设施层。

**核心理念**：Harness = AI Agent 的操作系统。模型是 CPU，上下文窗口是 RAM，Harness 是 OS。

## 源码结构

```
harness-engineering/
├── README.md
└── skills/harness-engineering/
    ├── SKILL.md              # 主 Skill 文件
    └── references/           # 7 个参考模块
        ├── 01-project-setup.md       # 项目设置
        ├── 02-context-engineering.md  # 上下文工程
        ├── 03-constraints.md         # 约束与防护
        ├── 04-multi-agent.md         # 多 Agent 架构
        ├── 05-eval-feedback.md       # 评估与反馈
        ├── 06-long-running.md        # 长时间任务
        └── 07-diagnosis.md           # 诊断
```

## 研究课题

- Harness Engineering 完整体系研究（全部 7 个模块）

## 笔记目录

- `notes/` — 研究笔记，按主题组织

## 常用命令

```bash
# 查看项目状态
scripts/repo-study-status.sh --check-remote

# 翻译文档
# /repo-study translate
```
