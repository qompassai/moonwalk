# Capability doc — moonwalk

- **Server:** moonwalk 2.3.0 (`ai.qompass/moonwalk`)
- **Verdict: NOT an MCP server.**
  - Moonwalk is a Debug Adapter Protocol (DAP) server for Lua — it serves no MCP surface at all: no `server/discover`, no tools, no prompts, no resources.
  - This doc records that verdict in the fleet capability-doc format, with the probe evidence, so the fleet census stops carrying moonwalk as an MCP member.
  - The surface moonwalk actually serves — its DAP capabilities — is preserved and corrected in the appendix.
- **Implementation:** native launcher (C++) + Lua debugger core (`src/launcher`, `src/luadebug`); DAP advertisement in `extension/script/common/capabilities.lua`
- **Protocol era:** none for MCP (the card's `protocolEra: 2026-07-28` is a census artefact — see §6 gap 1); DAP per `docs/debugProtocol.json`
- **Transport:** stdio (DAP Content-Length framing)
- **Surface of record:**
  - The installed server at `/opt/moonwalk/bin/moonwalk` (specs at `/opt/moonwalk/specs/`, generated from source commit `8d29f30`)
  - This repo's source (doc base: `origin/main` @ `d8155ba`)
- **Probe date:** 2026-12-11
- **Probe basis: LIVE** — both probes below were run against the installed binary on the probe date.
  - MCP probe: `server/discover`, `tools/list`, `prompts/list`, `resources/list`, and `resources/templates/list` sent over stdio with era-2026-07-28 `_meta` (`io.modelcontextprotocol/protocolVersion` + `clientCapabilities`) returned **no response at all**; the process exited rc 0 with empty stdout and stderr.
  - DAP control probe: a Content-Length-framed DAP `initialize` request answered immediately with `success: true` and a 2,423-byte capabilities body.
- **Evidence rule:** every claim below traces to that live probe, to `/opt/moonwalk/specs/server.json` / `agent-card.json`, or to source in this tree — file named where it matters.
- **Scope:** this doc is descriptive and prescriptive only; it changes no code.
- **File-history note:** this path previously held only the DAP capabilities table.
  - That table is preserved in the appendix, corrected where the live probe and `extension/script/common/capabilities.lua` disagree with it.

---

## Format spec — the fixed section set for every fleet capability doc

- Every fleet MCP server carries one capability doc in its repo's docs, following this exact section set, in this order:
  - **0. Header**
    - Server name, version, registry name, implementation, protocol era, transport
    - The surface of record (installed binary / card / specs) and the date of the probe the doc rests on
    - Example:
    ```markdown
    # Capability doc — moonwalk

    - **Server:** moonwalk 2.3.0 (`ai.qompass/moonwalk`)
    - **Verdict: NOT an MCP server** — a DAP server for Lua; no MCP surface exists.
    - **Transport:** stdio (DAP Content-Length framing)
    - **Surface of record:** the installed server at `/opt/moonwalk/bin/moonwalk` (probe date 2026-12-11)
    ```
  - **1. Instructions**
    - The server's `instructions` string, drafted to the surveyed pattern (see the fleet instructions survey)
    - First line ≤ 250 chars carrying the key rule (some clients show only the first 250 chars of a deferred server's first line)
    - Call rules paired with skip rules
    - Failure behaviour stated
    - Total ≤ 2,048 chars (the known client truncation ceiling)
    - The doc prints the string verbatim and its two counts
    - Example (moonwalk's §1 entry — the no-surface form):
    ```markdown
    - **Current state: none — and none is draftable.**
      - There is no discover/initialize result to carry an `instructions` string; the MCP probe received no response at all.
    ```
  - **2. Capability declarations**
    - Field by field, alphabetical (completions, experimental, extensions, logging, prompts, resources, tools)
    - Current declaration (from a live discover/probe or the code)
    - Recommended declaration
    - The behaviour that backs it — or why it stays undeclared
    - No recommended declaration without the behaviour that backs it
    - Example (one field, as moonwalk enters it — it enters nothing):
    ```json
    "tools": {}
    ```
    - Example (the field's doc entry):
    ```markdown
    - **Current:** undeclared — no MCP capabilities object exists
    - **Recommended:** stay undeclared
    - **Why:** `tools/list` was never answered; there is no tool list to declare.
    ```
  - **3. Per-tool annotations**
    - A table over *every* tool from a live `tools/list`
    - The four hints (readOnly, destructive, idempotent, openWorld)
    - Current value (or "unset → spec default") and recommended value
    - Each justified by what the tool does in code
    - The meaning of each hint, with its spec citation
    - Example (moonwalk's table is empty — the probe evidence stands in place of rows):
    ```markdown
    | Tool | readOnly | destructive | idempotent | openWorld | Justification |
    |---|---|---|---|---|---|
    | _(no rows — live `tools/list` returned no response; the tool count is 0)_ | — | — | — | — | No MCP tool exists to annotate. |
    ```
  - **4. Completions candidates**
    - Which prompt arguments / resource-template variables should complete, and from which server-held set
    - If no surface exists where completions apply, the doc says so plainly, with the evidence
    - Example (the exchange a candidate would serve, if a surface existed):
    ```json
    → { "method": "completion/complete",
        "params": {
          "ref": { "type": "ref/prompt", "name": "recall" },
          "argument": { "name": "note", "value": "dec" } } }

    ← { "result": { "completion": {
          "values": ["decisions.md", "december-walk.md"],
          "total": 2, "hasMore": false } } }
    ```
    - Example (the no-surface verdict, as moonwalk's doc states it):
    ```markdown
    - **Verdict: none.** No prompts, no resource templates, and no MCP handler exist — there is no argument surface a `completion/complete` handler could serve.
    ```
  - **5. Structured-output candidates**
    - Which tools should declare `outputSchema` and return `structuredContent` (schema shape sketched for the top candidates)
    - Which stay text, and why
    - Example (one candidate's declaration, for a server that has tools — moonwalk has none):
    ```json
    "outputSchema": { "type": "object", "properties": { "file": { "type": "string" }, "content_sha256": { "type": "string" } }, "required": ["file", "content_sha256"] }
    ```
  - **6. Gaps summary**
    - The delta between current and recommended, ordered by value
    - The implementation backlog this doc creates
    - Example (one gap entry):
    ```markdown
    - **1. Moonwalk is enrolled in the fleet MCP census as if it were an MCP server.**
      - Its card and specs are discovery records for a DAP server; counting it as an MCP member misstates the fleet surface.
      - Fix: correct the census/card classification. No server code change.
    ```

---

## 1. Instructions

- **Current state: none — and none is draftable for this server.**
  - There is no MCP discover/initialize result to carry an `instructions` string: the live MCP probe of `/opt/moonwalk/bin/moonwalk` (2026-12-11) received no response to any method, and the process exited rc 0 silently.
  - In source, no `get_info`, MCP handler, or instructions text exists anywhere in the tree; `src/` is the C++ launcher and the luadebug core, and `script/` / `extension/script/` are the DAP backend and front end.
  - The card says the same thing in its own words: "moonwalk's surface is DAP, not MCP" (`/opt/moonwalk/specs/server.json`, `agent-card.json`).
- **No draft string is supplied, deliberately:**
  - The surveyed drafting pattern presupposes a served tool list — call/skip pairs name tools, and failure behaviour names the server's refusals.
  - Moonwalk serves no MCP tools and issues no MCP refusals, so any drafted string would describe a surface that does not exist and would mislead a client that read it.
  - If an MCP face is ever commissioned for moonwalk (a separate Owner act — see §6 gap 3), its `instructions` string is drafted in that act, against the tools that face actually serves.
- **The DAP analogue, for the record:**
  - What a DAP client learns at session start is the `initialize` response's capabilities body (appendix), not an instructions string.
  - Caller guidance for moonwalk lives in `README.md` (adapter registration, launch/attach configurations), which is the correct home for it while the surface is DAP.
- **Counts:** not applicable — no string exists to count.
- **Cite:** [MCP schema — `instructions` on the discover/initialize result](https://modelcontextprotocol.io/specification/2026-07-28/schema)
- **What you enter** (moonwalk enters nothing — there is no result object to carry the field):

```json
"instructions": "<not entered — no MCP discover/initialize result exists>"
```

## 2. Capability declarations

- **Source:** the live MCP probe (no capabilities object was ever returned) plus the card/specs of record.
- **Current declarations, as returned:** none — the probe received no `server/discover` result, so there is no `capabilities` object to quote.
- **What the card declares instead** (`/opt/moonwalk/specs/agent-card.json`):
  - `implementation: dap`, `interface: dap` — correct.
  - `invocation`: `command: /opt/moonwalk/bin/moonwalk`, `args: []`, `transport: stdio`, `protocolEra: 2026-07-28` — the invocation and transport are correct for DAP-over-stdio; the `protocolEra` value is an MCP era string applied to a DAP server (see §6 gap 1).
- **Net:**
  - Every MCP capability field below is undeclared because no MCP server exists to declare it.
  - The recommended declaration in every case is to stay undeclared; the corrective work is in the census/card classification (§6 gap 1), not in any declaration.

### completions

- **Current:** undeclared — no MCP capabilities object exists
- **Recommended:** stay undeclared
- **Why:**
  - No surface exists for completions to attach to: no prompts and no resource templates are served, and no MCP handler exists at all (see §4).
  - Not to be confused with DAP: the DAP `completions` request is a different protocol's feature, and moonwalk advertises `supportsCompletionsRequest: true` for it (appendix).
- **Cite:** [MCP — Completion](https://modelcontextprotocol.io/specification/2026-07-28/server/utilities/completion)
- **What you enter** (only if a surface existed — moonwalk enters nothing):

```json
"completions": {}
```

### experimental

- **Current:** undeclared — no MCP capabilities object exists
- **Recommended:** stay undeclared
- **Why:**
  - The server offers no MCP capability, experimental or otherwise.
  - Its entire surface is DAP, which is not an MCP experimental feature.
- **Cite:** [MCP schema — `experimental` capability map](https://modelcontextprotocol.io/specification/2026-07-28/schema)
- **What you enter** (moonwalk enters nothing):

```json
"experimental": {}
```

### extensions

- **Current:** undeclared in MCP terms — no MCP capabilities object exists
  - The agent card's `capabilities.extensions` entry (`https://qompass.ai/extensions/mcp-interface/v1`) is an A2A-card extension carrying invocation facts; it is not an MCP `extensions` declaration and no MCP client consumes it as one.
- **Recommended:** stay undeclared
- **Why:**
  - There is no MCP extension behaviour to back a declaration: no UI resource, no MCP tasks surface, nothing beyond the (absent) core surface.
  - The card extension's own description states the interface "is MCP over stdio" in its boilerplate while its params say `interface: dap` — that internal contradiction is a card defect, recorded as §6 gap 1, not an extensions declaration to keep.
- **Cite:** [MCP — Extensions overview](https://modelcontextprotocol.io/extensions/overview)
- **What you enter** (moonwalk enters nothing):

```json
"extensions": { "io.modelcontextprotocol/ui": { "mimeTypes": ["text/html;profile=mcp-app"] } }
```

### logging

- **Current:** undeclared — no MCP capabilities object exists
- **Recommended:** stay undeclared
- **Why:**
  - The server emits no MCP `notifications/message`; the DAP backend's logging goes to its own log channels (e.g. `/opt/moonwalk/client.log` in the install tree).
  - Logging is also deprecated in the 2026-07-28 era.
- **Cite:** [MCP — Logging](https://modelcontextprotocol.io/specification/2026-07-28/server/utilities/logging)
- **What you enter** (moonwalk enters nothing):

```json
"logging": {}
```

### prompts

- **Current:** undeclared — no MCP capabilities object exists
- **Recommended:** stay undeclared
- **Why:**
  - The server defines no MCP prompts; `prompts/list` in the live probe was never answered.
  - Its caller guidance belongs in `README.md` while the surface is DAP (§1).
- **Cite:** [MCP — Prompts](https://modelcontextprotocol.io/specification/2026-07-28/server/prompts)
- **What you enter** (moonwalk enters nothing):

```json
"prompts": { "listChanged": false }
```

### resources

- **Current:** undeclared — no MCP capabilities object exists
- **Recommended:** stay undeclared
- **Why:**
  - No MCP resources exist: `resources/list` and `resources/templates/list` in the live probe were never answered, and no resource code exists in source.
  - The files under `/opt/moonwalk/` (runtimes, scripts, config) are the DAP server's install payload, not MCP resources.
- **Cite:** [MCP — Resources](https://modelcontextprotocol.io/specification/2026-07-28/server/resources)
- **What you enter** (moonwalk enters nothing):

```json
"resources": {}
```

### tools

- **Current:** undeclared — no MCP capabilities object exists
- **Recommended:** stay undeclared
- **Why:**
  - `tools/list` in the live probe was never answered; the live tool count is 0.
  - In source there is no tool registry, tool definition, or `call_tool` path — debugging operations are DAP requests (`launch`, `attach`, `setBreakpoints`, `stackTrace`, …), not MCP tools.
- **Cite:** [MCP — Tools](https://modelcontextprotocol.io/specification/2026-07-28/server/tools)
- **What you enter** (moonwalk enters nothing):

```json
"tools": {}
```

## 3. Per-tool annotations

- **Source:** live `tools/list` against the installed server — **0 tools**.
  - The probe's `tools/list` (id 2) received no response; neither did any other MCP method, and the process exited rc 0 with empty stdout/stderr.
  - There are therefore no current annotation values to tabulate and no recommended values to set: annotations attach to tools, and there are none.
- **In source:** no tool definitions exist to carry annotations — no MCP code of any kind is present in `src/`, `script/`, or `extension/script/`.
- **Cite:** [MCP — Tools (annotations)](https://modelcontextprotocol.io/specification/2026-07-28/server/tools)
- **What you enter** (moonwalk enters nothing — the block below is the annotation shape, shown so a future MCP face follows the fleet form):

```json
"annotations": { "readOnlyHint": true, "destructiveHint": false, "idempotentHint": true, "openWorldHint": false }
```

- **What each hint means** (spec wording, [MCP schema — `ToolAnnotations`](https://modelcontextprotocol.io/specification/2026-07-28/schema)):
  - **`readOnlyHint`** — if true, the tool does not modify its environment.
    - Default when omitted: **false**.
    - Cite: [MCP schema — `ToolAnnotations`](https://modelcontextprotocol.io/specification/2026-07-28/schema)
  - **`destructiveHint`** — if true, the tool may perform destructive updates to its environment; if false, the tool performs only additive updates.
    - Meaningful only when `readOnlyHint` is false.
    - Default when omitted: **true**.
    - Cite: [MCP schema — `ToolAnnotations`](https://modelcontextprotocol.io/specification/2026-07-28/schema)
  - **`idempotentHint`** — if true, calling the tool repeatedly with the same arguments will have no additional effect on its environment.
    - Meaningful only when `readOnlyHint` is false.
    - Default when omitted: **false**.
    - Cite: [MCP schema — `ToolAnnotations`](https://modelcontextprotocol.io/specification/2026-07-28/schema)
  - **`openWorldHint`** — if true, the tool may interact with an "open world" of external entities; if false, the tool's domain of interaction is closed.
    - The schema's own example: the world of a web search tool is open, whereas that of a memory tool is not.
    - Default when omitted: **true**.
    - Cite: [MCP schema — `ToolAnnotations`](https://modelcontextprotocol.io/specification/2026-07-28/schema)
  - **Standing caveat (the schema's own note):** all annotation properties are *hints* — they are not guaranteed to faithfully describe tool behaviour, and clients should never make tool-use decisions based on annotations received from untrusted servers.
    - Cite: [MCP — Tools](https://modelcontextprotocol.io/specification/2026-07-28/server/tools)

| Tool | readOnly | destructive | idempotent | openWorld | Justification |
|---|---|---|---|---|---|
| _(no rows — live `tools/list` returned no response; the tool count is 0)_ | — | — | — | — | No MCP tool exists to annotate. Debugging operations are DAP requests, whose capability advertisement is the appendix table, not tool annotations. |

## 4. Completions candidates

- **Verdict: none — plainly, with the evidence.**
- **Why:**
  - Completions attach to prompt arguments and resource-template variables.
  - No MCP prompts, resources, or resource templates exist, and no MCP handler exists at all: every list method in the live probe went unanswered.
  - There is no argument surface a `completion/complete` handler could serve, so the `completions` capability stays undeclared (§2).
- **The distinction worth recording:**
  - Moonwalk *does* support completions — in DAP.
    - `supportsCompletionsRequest: true` is in the live `initialize` response and in `extension/script/common/capabilities.lua`.
    - That serves a DAP client's `completions` request against the debuggee's Lua state; it is not MCP `completion/complete` and needs no MCP declaration.
  - If an MCP face is ever commissioned, its first completions candidate would be re-derived from that face's own prompt/template surface — nothing carries over automatically.
- **Cite:** [MCP — Completion](https://modelcontextprotocol.io/specification/2026-07-28/server/utilities/completion)
- **What you enter** (the exchange shape, for when a surface exists — moonwalk serves none today):

```json
→ { "method": "completion/complete",
    "params": {
      "ref": { "type": "ref/prompt", "name": "recall" },
      "argument": { "name": "note", "value": "dec" } } }

← { "result": { "completion": {
      "values": ["decisions.md", "december-walk.md"],
      "total": 2, "hasMore": false } } }
```

## 5. Structured-output candidates

- **Verdict: none — there are no tools to declare an `outputSchema` for.**
- **Why:**
  - `outputSchema` / `structuredContent` are per-tool MCP properties; the live tool count is 0 and no tool result of any kind is ever returned.
  - Nothing in source serialises an MCP result: the server's structured output is the DAP protocol's own JSON bodies (e.g. the `initialize` response's capabilities object), governed by `docs/debugProtocol.json`, not by MCP output schemas.
- **What stays text: nothing — the question does not arise.**
  - There are no MCP success results to structure and no MCP error results to keep as text; an MCP frame sent to this binary is not answered at all (§1, header).
  - DAP error responses are already structured DAP objects by that protocol's own rules.
- **Cite:** [MCP — Tools (`outputSchema` / `structuredContent`)](https://modelcontextprotocol.io/specification/2026-07-28/server/tools)
- **What you enter** (moonwalk enters nothing — the shape a future MCP face's first candidate would take):

```json
"outputSchema": { "type": "object", "properties": { "file": { "type": "string" }, "content_sha256": { "type": "string" } }, "required": ["file", "content_sha256"] }
```

## 6. Gaps summary — the backlog this doc creates, ordered by value

- **1. Moonwalk is enrolled in the fleet MCP census as if it were an MCP server, but it serves DAP only.**
  - `/opt/moonwalk/specs/server.json` + `agent-card.json` exist and were counted in the fleet MCP census, yet the binary answers no MCP method (live probe, 2026-12-11) and no MCP code exists in source.
  - The card/specs contradict themselves: the description and the `implementation: dap` / `interface: dap` params say DAP, while the card extension's boilerplate says the interface "is MCP over stdio", the invocation carries an MCP `protocolEra: 2026-07-28`, `supportedInterfaces` names the `mcp-interface/v1` binding, and the sole skill is tagged `"mcp"`.
  - Fix (census/card level, no server code): classify moonwalk as a DAP-only discovery record — excluded from MCP server counts and MCP client wiring — and correct the card's MCP boilerplate, `protocolEra`, binding, and skill tag to match its own `dap` params.
  - Until that lands, any client generated from this card will wire an MCP client to a DAP server and get silence.
- **2. The pre-existing DAP capabilities table at this path was stale against both source and the live server.**
  - It marked `supportsCompletionsRequest`, `supportsDataBreakpoints`, `supportsCancelRequest`, `supportsModulesRequest`, `supportsStepInTargetsRequest`, and `supportsBreakpointLocationsRequest` as "No (LuaDebug)", and `supportsSteppingGranularity` / `supportsGotoTargetsRequest` as unsupported.
  - `extension/script/common/capabilities.lua` advertises the first six as `true`, and the live `initialize` response (2026-12-11) confirms all six — plus `supportsBreakpointLocationsRequest: true` — in the served body.
  - Fix: the appendix to this doc carries the corrected table; a future DAP-side doc pass should regenerate the table from `capabilities.lua` instead of maintaining it by hand.
- **3. No MCP face exists — by design, and this doc does not create one.**
  - Moonwalk's clients are DAP clients (Neovim natively, VS Code, other DAP consumers); nothing in the record shows an unmet need an MCP face would serve.
  - Building one is a new commission, not a gap fix: it would need its own tool design, and only then do §1–§5 of this format acquire real content for moonwalk.
  - This doc's §§1–5 should be re-run in full if that commission ever lands.
- **Everything else probed needs no work:**
  - The DAP surface itself is live and answers `initialize` correctly with a rich capabilities body (appendix).
  - The invocation of record (`/opt/moonwalk/bin/moonwalk`, no args, stdio) is correct — for DAP.
  - The bundled per-version runtimes under `/opt/moonwalk/runtime/` (Lua 5.1–5.5, LuaJIT) match the card's description.

---

## Appendix — the surface moonwalk actually serves: DAP capabilities

- **Source of record:** `extension/script/common/capabilities.lua`, confirmed live by the DAP `initialize` probe of the installed binary (2026-12-11).
- **Reading note:** this table supersedes the table that previously stood alone at this path; entries the old table marked "No (LuaDebug)" that are `true` in source and live are corrected here and named in §6 gap 2.

| Capability | Served |
|---|---|
| supportsConfigurationDoneRequest | Yes |
| supportsFunctionBreakpoints | Yes |
| supportsConditionalBreakpoints | Yes |
| supportsHitConditionalBreakpoints | Yes |
| supportsEvaluateForHovers | Yes |
| exceptionBreakpointFilters | Yes (8 filters: runtime, assert, error, syntax, other, lua, native, panic) |
| supportsSetVariable | Yes |
| supportsRestartFrame | Yes |
| supportsRestartRequest | Yes |
| supportsExceptionInfoRequest | Yes |
| supportTerminateDebuggee | Yes |
| supportSuspendDebuggee | Yes |
| supportsDelayedStackTraceLoading | Yes |
| supportsLoadedSourcesRequest | Yes |
| supportsLogPoints | Yes |
| supportsTerminateThreadsRequest | Yes |
| supportsSetExpression | Yes |
| supportsTerminateRequest | Yes |
| supportsReadMemoryRequest | Yes |
| supportsWriteMemoryRequest | Yes |
| supportsDisassembleRequest | Yes |
| supportsInstructionBreakpoints | Yes |
| supportsClipboardContext | Yes |
| supportsCompletionsRequest | Yes |
| supportsModulesRequest | Yes |
| supportsCancelRequest | Yes |
| supportsDataBreakpoints | Yes |
| supportsStepInTargetsRequest | Yes |
| supportsBreakpointLocationsRequest | Yes |
| supportsExceptionFilterOptions | Yes |
| supportsANSIStyling | Yes |
| supportsStepBack | No |
| supportsGotoTargetsRequest | No |
| supportsSteppingGranularity | No (not advertised in `capabilities.lua` or the live response) |
