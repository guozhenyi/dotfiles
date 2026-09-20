---
trigger: always_on
---

## 系统可用工具

执行前先检查工具是否可用，优先使用现代化替代方案：

- **文件查找**: 可以使用 `fd` 代替 `find`，语法更简洁。
- **文本搜索**: 可以使用 `rg` 代替 `grep`，速度更快。

<!-- CODEGRAPH_START -->
## CodeGraph

In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root), reach for it BEFORE grep/find or reading files when you need to understand or locate code:

- **MCP tool** (when available): `codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
- **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the same output.

If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's decision.
<!-- CODEGRAPH_END -->

## 浏览器自动化 (Playwright CLI)

- **默认模式**：调用 `playwright-cli` 时始终加 `--headed`（如 `playwright-cli open --headed <url>`），便于人机协同观察。
- **例外**：仅当任务明确要求纯后台运行时，才使用 headless 模式。

## 文件与代码规范

### 换行符规则
- **已有文件**：严格保留原有换行符格式（LF / CRLF / CR），禁止擅自转换。
- **新建文件**：统一使用 `LF`。

