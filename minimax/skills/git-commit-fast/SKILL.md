---
name: git-commit-fast
description: |
  读取 Git 暂存区内容，生成一句中文 Conventional Commits 标题并直接执行 git commit，不写正文要点、不做任何额外校验。
  这是 git 提交的默认技能：用户只提到提交 / commit 而没有特别说明时，选本技能。
  Use this skill when the user wants a quick, minimal commit: "快速提交"、"直接提交"、"简单提交"、"只写标题"、
  "不用写要点"、"别检查直接提交"，或明确表示只想尽快把暂存内容提交掉；也用于用户只说"提交"/"commit"而未指明提交信息形态的默认情形。
  Do NOT use for: 需要在正文列出变更要点的提交（改用 git-commit-fast-body 技能）、需要完整校验的正式提交（改用 git-commit-strict 技能）、
  只查看 diff 不提交、revert / amend 上一条提交、push 推送远端，以及与 git 提交无关的编码或写作请求。
descriptions:
  zh-Hans: "默认提交方式：读暂存区 → 生成中文提交标题 → 直接 git commit，不写正文要点、不做额外检查。"
displayNames:
  zh-Hans: "默认提交（仅标题）"
---

# Git Commit Fast

只做三件事：读暂存区 → 写一行中文标题 → 提交。正文不写要点。

## Procedure

1. 读暂存区三视图：

   ```bash
   git status --short
   git diff --cached --stat
   git diff --cached
   ```

   stat 看规模、status 看改了哪些文件、diff 看改了什么，三者合起来才够写出一句概括改动主旨的标题。

2. 从以下 Conventional Commits 前缀中挑最贴切的一个：feat, fix, style, refactor, perf, test, docs, chore, ci, build, revert。

3. 用中文写标题，格式 `<前缀>: <中文描述>`，一行概括本次改动的主旨；描述写"做了什么"，不逐条罗列要点。
   **不要加 scope 括号**：写 `fix: 修正菜单激活项的类型推导`，不写 `fix(layout): 修正菜单激活项的类型推导`。

4. 直接执行 git commit，标题用单个 `-m` 传入，不加任何正文段落：

   ```powershell
   $msg = 'feat: 中文标题'
   git commit -m $msg
   ```

5. 回报结果：commit 短哈希、标题、变更文件数。

## Output contract

- 仓库里产生一条 commit，message 只有一行标题（`<前缀>: <中文描述>`，不带 scope 括号），没有正文、没有要点列表。
- 最终回复给出 commit 短哈希、标题与变更文件数。
- 只给建议而不落库不算完成。

## Failure handling

- 暂存区为空 → 不执行提交，说明暂存区为空并请用户先暂存改动；不擅自 `git add -A`。
- pre-commit 钩子失败 → 如实转述钩子输出，不擅自用 `--no-verify` 绕过。
- 本技能不做的检查：暂存区自洽性校验、类型检查或构建、提交后二次验证。需要这些请走 git-commit-strict 技能。
- 需要在正文列出变更要点时，改用 git-commit-fast-body 技能。

## Windows (win32) platform notes

- 标题是单行，用普通字符串即可；标题里含单引号时改用双引号包裹。
- 只用单个 `-m`；多个 `-m` 之间会插入空行，会凭空多出正文。
- 非交互终端里如遇分页器挂起，改用 `git --no-pager diff --cached`。

## Examples

Input: 暂存区含 20 个 CRUD 页面把 `proxy.xxx` 全局调用换成显式导入。
Output: 提交 `refactor: 视图层类型安全重构，规范化全局能力调用`，message 只有这一行，无正文。
