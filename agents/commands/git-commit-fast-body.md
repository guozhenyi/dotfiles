---
description: 根据暂存区内容生成中文 commit msg 并提交，正文用要点列出核心变更
agent: build
---

读取 Git 暂存区内容，生成中文 Conventional Commits 标题，并在正文中用要点列出核心变更，然后直接提交。

查看已暂存的文件变更，参考如下命令：
git status --short
git diff --cached --stat
git diff --cached

## 生成标题

1. 三个视图合起来看：stat 看改动规模、status 看改了哪些文件、diff 看具体改了什么，据此写出一句概括本次改动主旨的标题。
2. 从以下 Conventional Commits 前缀中选择最贴切的一个：feat, fix, style, refactor, perf, test, docs, chore, ci, build, revert
3. commit message 用中文编写，格式为 `<前缀>: <中文描述>`，一行概括本次改动的主旨；描述写"做了什么"，不逐条罗列要点。
4. 不要加 scope 括号：写 `fix: 修正菜单激活项的类型推导`，不写 `fix(layout): 修正菜单激活项的类型推导`。

## 正文要点

- 变更较多时在正文中用要点列出，每条只写核心变更、略去实现细节（如"用 / 替换 join"）。
- 标题已涵盖的内容不要在要点中重复；无足轻重的细节（如"移除多余 import"）无需列出；标题能说清时，要点可省略。
- 要点合并到同一个 `-m` 中用换行分隔，不要拆成多个 `-m`——多个 `-m` 之间会插入空行，把正文拆成多段。

## 执行提交

直接执行 git commit 命令提交，不要只给我建议。标题与要点合并到单个 `-m` 传入：

```powershell
$msg = @'
feat: 中文标题

- 要点一
- 要点二
'@
git commit -m $msg
```

变更较少、只写标题时，单行传入即可：

```powershell
$msg = 'feat: 中文标题'
git commit -m $msg
```

## 约束与异常处理

- 暂存区为空 → git commit 会直接失败退出（nothing to commit, working tree clean）；此时说明暂存区为空并请用户先暂存改动，不要擅自 `git add -A`。
- pre-commit 钩子失败 → 如实转述钩子输出，不擅自用 `--no-verify` 绕过。
- 只给建议而不落库不算完成。
- 不做额外检查：暂存区自洽性校验、类型检查或构建、提交后二次验证，这些都不在本命令范围内。
- Windows 注意事项：标题是单行，用普通字符串即可，标题里含单引号时改用双引号包裹。

完成后输出：commit 短哈希、标题、变更文件数。
