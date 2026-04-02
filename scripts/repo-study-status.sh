#!/bin/bash
# repo-study-status.sh - 检查 study 项目状态

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
META_FILE="$PROJECT_DIR/.study-meta.json"

# 默认参数
JSON_OUTPUT=false
CHECK_REMOTE=false

# 解析参数
while [[ $# -gt 0 ]]; do
  case $1 in
    --json) JSON_OUTPUT=true ;;
    --check-remote) CHECK_REMOTE=true ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
  shift
done

# 检查 meta 文件
if [ ! -f "$META_FILE" ]; then
  echo "Not a repo-study project: .study-meta.json not found"
  exit 1
fi

# 基础信息
DIR_NAME=$(basename "$PROJECT_DIR")
NAME_ENDS_STUDY="no"
[[ "$DIR_NAME" == *-study ]] && NAME_ENDS_STUDY="yes"

MANAGED_BY=$(jq -r '.managedBy.skill // "unknown"' "$META_FILE")
REPO_NAME=$(jq -r '.repo.name' "$META_FILE")
REPO_OWNER=$(jq -r '.repo.owner' "$META_FILE")
REPO_BRANCH=$(jq -r '.repo.branch' "$META_FILE")
LOCAL_SHA=$(jq -r '.repo.commitSha // empty' "$META_FILE")

# 远程检查
REMOTE_STATUS="unknown"
REMOTE_SHA=""
if [ "$CHECK_REMOTE" = true ]; then
  REMOTE_SHA=$(gh api "repos/${REPO_OWNER}/${REPO_NAME}/commits/${REPO_BRANCH}" --jq '.sha' 2>/dev/null)
  if [ -n "$REMOTE_SHA" ]; then
    if [ "$REMOTE_SHA" = "$LOCAL_SHA" ]; then
      REMOTE_STATUS="up-to-date"
    else
      REMOTE_STATUS="outdated"
    fi
  fi
fi

# Topics 统计
TOPIC_COUNT=$(jq '.topics | length' "$META_FILE")

if [ "$JSON_OUTPUT" = true ]; then
  jq -c --arg rs "$REMOTE_STATUS" --arg rsha "$REMOTE_SHA" '
    . + {
      status: {
        currentDir: $ENV.PWD,
        checks: { nameEndsWithStudy: ($rs != "unknown"), hasStudyMeta: true },
        projectOrigin: (if .managedBy.skill == "repo-study" then "repo-study-managed" else "non-repo-study" end),
        createdByRepoStudy: .managedBy.createdBySkill,
        remoteCheck: { enabled: true, status: $rs, localCommitSha: .repo.commitSha, remoteCommitSha: $rsha }
      },
      summary: {
        topicCount: (.topics | length),
        questionCount: ([.topics[].progress.questionCount] | add),
        noteCount: ([.topics[].progress.noteCount] | add),
        guideCount: ([.topics[].progress.guideCount] | add),
        skillTemplateCount: ([.topics[].progress.skillTemplateCount] | add),
        runnableSkillCount: ([.topics[].progress.runnableSkillCount] | add)
      }
    }
  ' "$META_FILE"
else
  echo "Repo Study Status"
  echo "Current Directory: $PROJECT_DIR"
  echo "Directory Suffix (*-study): $NAME_ENDS_STUDY"
  echo "Study Meta (.study-meta.json): yes"
  echo "Project Origin: $( [ "$MANAGED_BY" = "repo-study" ] && echo "repo-study-managed" || echo "non-repo-study" )"
  echo "Created By repo-study: $(jq -r '.managedBy.createdBySkill' "$META_FILE")"

  if [ "$CHECK_REMOTE" = true ]; then
    echo "Remote Check: $REMOTE_STATUS"
    echo "Local Commit: ${LOCAL_SHA:0:7}"
    [ -n "$REMOTE_SHA" ] && echo "Remote Commit: ${REMOTE_SHA:0:7}"
  fi

  echo ""
  echo "Topics: $TOPIC_COUNT"
  jq -r '.topics[] | "\(.id) [\(.category)]\n   progress: questions=\(.progress.questionCount) notes=\(.progress.noteCount) guides=\(.progress.guideCount) skill_templates=\(.progress.skillTemplateCount) runnable_skills=\(.progress.runnableSkillCount)"' "$META_FILE"
fi
