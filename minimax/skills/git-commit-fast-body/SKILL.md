---
name: git-commit-fast-body
description: |
  读取 Git 暂存区内容，生成中文 Conventional Commits 标题并在正文列出变更要点，然后直接执行 git commit，全程不做任何额外校验。
  Use this skill when the user wants a quick commit 且明确要在正文把改动逐条列出来: "带要点提交"、"把改动列出来"、
  "详细一点的提交信息"、"提交并列出要点"。
  注意：用户只说"提交"/"commit"/"快速提交"/"直接提交"而没有点名要点时，默认走 git-commit-fast 技能，不走本技能。
  Do NOT use for: 只想要一行标题、不要正文要点的极简提交（改用 git-commit-fast 技能）、需要完整校验的正式提交（改用 git-commit-strict 技能）、
  只查看 diff 不提交、revert / amend 上一条提交、push 推送远端，以及与 git 提交无关的编码或写作请求。
descriptions:
  zh-Hans: "带要点提交：读暂存区 → 生成中文标题与要点列表 → 直接 git commit，不做额外检查。"
displayNames:
  zh-Hans: "快速提交（带要点）"
---

# Git Commit Fast Body

读暂存区 → 写中文标题 → 写正文要点列表 → 提交。

## Procedure

1. 读暂存区三视图：

   ```bash
   git status --short
   git diff --cached --stat
   git diff --cached
   ```

   stat 看规模、status 看改了哪些文件、diff 看改了什么，三者合起来才够选前缀、拆要点。

2. 从以下 Conventional Commits 前缀中挑最贴切的一个：feat, fix, style, refactor, perf, test, docs, chore, ci, build, revert。

3. 用中文写提交标题，格式 `<前缀>: <中文描述>`。
   **不要加 scope 括号**：写 `fix: 修正菜单激活项的类型推导`，不写 `fix(layout): 修正菜单激活项的类型推导`。

4. 正文用要点列出核心变更——这是本技能的重点：

   - 每条以 `- ` 开头，一行一条；
   - 只写「改了什么行为」，略去实现细节（如"用 / 替换 join"）；
   - 标题已涵盖的内容不要重复；
   - 无足轻重的细节（如"移除多余 import"）不列；
   - 标题能说清时，正文可整段省略，只提交标题。

5. 直接执行 git commit，正文要点合并进同一个 `-m`——多个 `-m` 之间会被插入空行，把列表格式打散。

   ```powershell
   $msg = @'
   feat: 中文标题

   - 要点一
   - 要点二
   '@
   git commit -m $msg
   ```

6. 回报结果：commit 短哈希、标题、变更文件数。

## Output contract

- 仓库里产生一条 commit，message 为 `<前缀>: <中文描述>`（不带 scope 括号）+ `- ` 要点列表。
- 最终回复给出 commit 短哈希、标题与变更文件数。
- 只给建议而不落库不算完成。

## Failure handling

- 暂存区为空 → 不执行提交，说明暂存区为空并请用户先暂存改动；不擅自 `git add -A`。
- pre-commit 钩子失败 → 如实转述钩子输出，不擅自用 `--no-verify` 绕过。
- 本技能不做的检查：暂存区自洽性校验、类型检查或构建、提交后二次验证。需要这些请走 git-commit-strict 技能。
- 只要一行标题、不要正文要点时，改用 git-commit-fast 技能。

## Windows (win32) platform notes

- 多行 commit message 用 PowerShell here-string，避免引号与转义问题；结束标记 `'@` 必须顶格独占一行。
- 正文要点不要拆成多个 `-m`，参数之间会产生空行。
- 非交互终端里如遇分页器挂起，改用 `git --no-pager diff --cached`。

## Examples

Input: 暂存区含 20 个 CRUD 页面把 `proxy.xxx` 全局调用换成显式导入。
Output: 提交 `refactor: 视图层类型安全重构，规范化全局能力调用`，正文 3 条要点。
