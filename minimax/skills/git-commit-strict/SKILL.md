---
name: git-commit-strict
description: |
  根据已暂存的 Git 变更生成中文 Conventional Commits 提交信息，并直接执行 git commit（含完整校验步骤）。
  Use this skill when the user explicitly asks for a formal/checked commit: "完整校验"、"严格提交"、"正式提交"，
  或明确要求在提交前做暂存区自洽性校验、类型检查、构建等把关步骤。
  触发短语包括：严格提交、完整校验后提交、正式提交。
  默认不走本技能：用户只说"提交"/"commit"而没有特别说明时，改用 git-commit-fast 技能；
  只在正文列出变更要点的快速提交用 git-commit-fast-body 技能。
  Do NOT use for: 只看 diff 不提交、revert 撤销提交、amend 改上一条提交、push 推送远端、
  以及与 git 提交无关的编码或写作请求。
descriptions:
  zh-Hans: "严格提交：校验暂存区后生成中文提交信息并提交；仅在明确要求完整校验时使用。"
displayNames:
  zh-Hans: "严格提交（完整校验）"
---

# Git Commit Strict

把已暂存的变更转成一条可读的中文提交信息，并真的落库。

## Inputs to collect

- 通常无需追问：用户说"提交"时，对象默认是当前暂存区（`git diff --cached`）的变更。
- 暂存区为空但工作区有未暂存改动时，先说明"暂存区为空"，再问是提交全部改动还是先暂存指定文件；不要擅自 `git add -A`。
- 变更明显横跨多个不相关主题（如同时改业务代码和发布脚本）时，按主题拆分暂存；无法判断归属时问一次。

## Procedure

1. 读暂存区三视图：`git status --short`、`git diff --cached --stat`、`git diff --cached`。
   原因：只看 stat 会漏掉改动性质，只看 status 会漏掉内容，缺任一视角都会选错前缀。

2. **校验暂存区是否自洽**——最容易翻车的一步。
   逐条检查暂存文件里新增的 import / 类型 / 常量是否已存在于 HEAD，而不是只存在于工作区：
   - 已跟踪文件用 `git show HEAD:<path>` 核对内容；
   - 新增文件用 `git ls-files --error-unmatch <path>` 判断是否入库。
   若暂存内容依赖了未暂存或未跟踪的文件，这笔提交一旦提交就是坏的（构建失败、类型报错、运行时找不到模块）。
   处理方式：把依赖文件一并 `git add` 进本次提交，并在最终回复里写明"额外补进了哪些文件、为什么"。
   原因：用户的诉求是"提交暂存的变更"，不是"提交一个跑不起来的快照"。

3. 选前缀，按改动的主导性质只选一个，不要罗列多个：
   - feat 新功能、新页面、新接口
   - fix 缺陷修复、行为纠错
   - refactor 重构且不改变外部行为（结构调整、调用方式替换、类型收紧）
   - style 仅样式与格式
   - perf 性能优化
   - docs 文档
   - chore 杂项（依赖、脚本、配置、构建杂务）
   - test 测试
   - ci 流水线
   - build 构建系统与打包
   - revert 回滚
   选完自检一句："这次提交被 revert 后，用户会少掉什么？"答不上来说明前缀或描述没抓住重点。

4. 写标题：`<前缀>: <中文描述>`。
   - 描述写"做了什么"，不写"改了哪些文件"。
   - 一句话讲清主旨，控制在 40 个汉字以内。
   - **不要加 scope 括号**：写 `fix: 修正菜单激活项的类型推导`，不写 `fix(layout): 修正菜单激活项的类型推导`。改动属于哪一类由描述文字表达，不靠 scope 标注。

5. 写正文要点，仅在改动较多时写；标题能说清时可整段省略：
   - 每条一行，以 `- ` 开头；
   - 标题已覆盖的内容不要重复；
   - 略去实现细节（"用 / 替换 join"、"移除多余 import" 这类不写）；
   - 有价值的发现单列一条，例如"修正了某处引用名写错导致的重置失效"。

6. 执行提交。正文要点必须合并进同一个 `-m`：多个 `-m` 之间会插入空行，把列表格式打散。

7. 验证：`git log -1 --stat` 确认提交成功、文件数与预期一致，并如实报告哪些改动仍未提交。

## Output contract

- 仓库里产生一条 commit，message 为 `<前缀>: <中文描述>`（不带 scope 括号），可选要点列表。
- 最终回复包含：commit 短哈希与标题、变更文件数、额外补进暂存区的文件（若有及原因）、仍未提交的剩余改动。
- 不接受"只给建议不提交"。

## Failure handling

- 暂存区为空 → 不执行提交，先问用户要提交什么。
- pre-commit 钩子失败 → 如实转述钩子输出，不擅自用 `--no-verify` 绕过；除非用户明确要求。
- 校验发现暂存区不自洽 → 补齐依赖后提交，并在回复中说明补了什么。
- 仓库有类型检查或构建脚本、且本次改动涉及源码 → 提交前先跑一次（如 `npm run type-check`），失败先修再提交。

## Windows (win32) platform notes

多行 commit message 用 PowerShell here-string，避免引号与转义问题：

```powershell
$msg = @'
refactor: 中文标题

- 要点一
- 要点二
'@
git commit -m $msg
```

here-string 的结束标记 `'@` 必须顶格独占一行。正文不要拆成多个 `-m`，参数之间会产生空行。
非交互终端里先用 `git --no-pager diff --cached` 避免分页器挂起。

## Examples

Input: 暂存区含 20 个 CRUD 页面把 `proxy.xxx` 全局调用换成显式导入。
Output: 提交 `refactor: 视图层类型安全重构，规范化全局能力调用` + 3 条要点，并在回复里说明额外补进了 `row.ts` 等依赖文件及原因。
