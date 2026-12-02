---
name: webforms-lifecycle-analysis
description: Statically analyze ASP.NET Web Forms (VB.NET, .NET Framework 4.8) pages, user controls and master pages for page-lifecycle defects - Page_Load and IsPostBack misuse, ViewState and Session usage, server event handler wiring, dynamic control creation, data binding order, and duplicate or N+1 database calls per request. USE FOR - "dropdown resets on postback", "button click does nothing", "dynamic controls disappear", "Page_Load fires twice", "query runs twice", "ViewState too large", reviewing .aspx/.ascx/.master plus code-behind before or after a change. DO NOT USE FOR - applying the fix (fix-bug, implement-feature), non-Web Forms code, SQL tuning, business-rule analysis (domain-analysis), or static pages with no server controls.
user-invocable: false
---

# Web Forms Lifecycle Analysis

Read-only static analysis of Web Forms request handling. The outcome is a per-request trace (what runs, in which phase, with how many database calls) and an evidence-backed findings table. It never edits files and never runs the application. Use it from ANALYSIS or REVIEW routes, and from Developer before editing a page.

## When to Use

- A symptom that depends on postback order: lost input or selection, handler not firing, controls missing after a click, stale grid after a save, doubled list items.
- Reviewing a change to `.aspx`, `.ascx`, `.master` or their code-behind and designer files.
- Auditing a page for ViewState/Session weight, repeated queries or unsafe state use.

## When Not to Use

| Situation | Do instead |
|---|---|
| Page has no `runat="server"` controls and no code-behind (static page) | Report "not applicable: static page" with the evidence, then stop |
| MVC, Razor Pages, ASP.NET Core, Blazor | Not applicable; say so |
| Asked to fix or implement | Return the findings; fix-bug or implement-feature owns the change |
| Slow query plan, index or schema design | Out of scope; hand off to the SQL Server instruction |
| Business-rule correctness | domain-analysis |
| Injection, XSS or authorization defects seen along the way | Record as an escalation line; do not analyze in depth here |

## Inputs

| Input | Required | Notes |
|---|---|---|
| Target page, control or master | No | If absent, discover every `*.aspx`, `*.ascx`, `*.master` in the project |
| Symptom or change under review | No | Narrows the scenarios to trace |
| Code-behind, designer, Web.config, project file | Discover | Locate them yourself; never ask the user for paths |

## Workflow

### Step 1: Scope and stop conditions

1. Locate the markup, `.vb` code-behind, `.designer.vb`, `Web.config` and `.vbproj` (confirm `TargetFrameworkVersion` and language; do not assume 4.8 or VB).
2. Read the `<%@ Page/Control/Master %>` directive: `AutoEventWireup`, `EnableViewState`, `ViewStateMode`, `EnableSessionState`, `MasterPageFile`, `CodeBehind`/`Inherits`, `Trace`.
3. Read Web.config `pages`, `sessionState`, `machineKey` and `compilation` settings that apply. Machine-level defaults are assumed unless a file shows otherwise; say so.
4. Stop and report "not applicable" for static pages and non-Web Forms code. If the code-behind or a called data-access method cannot be read, continue with what is readable and list it as a gap.

### Step 2: Inventory

Per page, control and master, record:

| Item | Capture |
|---|---|
| Lifecycle handlers | PreInit, Init, Load, PreRender, Unload present? Each with its `IsPostBack` guard |
| Event handlers | Name, wiring style (`OnClick=` or `Handles`), accessibility, validation check |
| State | Every `ViewState(...)`, `Session(...)` key and ViewState-backed property: reader, writer, type |
| Dynamic controls | Where created, ID, parent, whether guarded, how events are wired |
| Data binding | Each `DataSource`/`DataSourceID`/`DataBind` call and the phase it runs in |
| Database calls | Every call site, followed through helpers until the command executes (`ExecuteReader`, `ExecuteScalar`, `ExecuteNonQuery`, `Fill`, LINQ enumeration) |

### Step 3: Trace the requests

Use this order; do not guess it:

| Phase | Facts that change decisions |
|---|---|
| PreInit | Master/theme; `IsPostBack` available; dynamic controls may be created here |
| Init | Runs innermost first (controls, then master, then page). ViewState is NOT loaded. Create dynamic controls here; set `ViewStateUserKey` here |
| LoadViewState, LoadPostData | Framework restores state and posted values (not user code) |
| Load (`Page_Load`) | Runs outermost first (page, master, then controls). State and posted values are already applied. Runs BEFORE control events |
| Change events, then the postback event | `TextChanged`/`SelectedIndexChanged` fire before `Click`/`Command`. Validators run first, but the handler still runs when invalid |
| LoadComplete, PreRender | Last point to bind data using the handler's result |
| SaveViewState, Render, Unload | State written to the page; too late to change output |

Trace each scenario and record: value of `IsPostBack`, what `Page_Load` does, the control values the handler sees, database calls made, and state written.

1. First GET.
2. One postback per distinct event source (Button click, AutoPostBack change, GridView paging, sorting or RowCommand).
3. Async postback if a `ScriptManager` exists. An UpdatePanel or Timer request runs the full lifecycle, `IsPostBack` is True, and only the rendering is partial.
4. The request after a `Response.Redirect`.

### Step 4: Apply the checks

Report only what the code evidences. Re-read the surrounding lines before reporting; guards, `EnableViewState` settings and data source controls often make an apparent defect harmless.

**Page_Load and IsPostBack**

| Pattern | Why it matters |
|---|---|
| Initial values set or lists bound in `Page_Load` without `If Not IsPostBack` | On postback this overwrites posted input and resets selections before the handler reads them, and repeats the data call |
| Data shown after a handler changed it is bound in `Page_Load` | Load runs before the handler, so the page displays stale data; rebind in the handler or PreRender |
| `AutoEventWireup="True"` with `Handles MyBase.Load` | `Page_Load` runs twice |
| `Response.Redirect(url)` inside `Try ... Catch ex As Exception` | The `ThreadAbortException` is caught, so the Catch (error label, logging, rollback) and Finally code run on the success path; the abort is re-raised afterwards. Use `Response.Redirect(url, False)`, `Context.ApplicationInstance.CompleteRequest()`, then `Return` |
| `Page.IsValid` read in `Page_Load` | Throws; validation has not run yet |
| Work that must run every request placed under `Not IsPostBack` | Dynamic controls and `EnableViewState=False` bindings vanish on postback |

**ViewState and Session**

| Pattern | Why it matters |
|---|---|
| `DataSet`, `DataTable` or large lists in ViewState | Every postback round-trips them. LOW until measured; confirm size with Trace, then MEDIUM if large |
| Plain private field filled in Load and read in a later request | Fields are not persisted; use a ViewState-backed property or rebuild |
| `ViewState("k")` cast without a `Nothing` check (Option Strict) | Null before first set, and unavailable in Init |
| Sensitive data in ViewState | Signed but readable by the client unless `ViewStateEncryptionMode` is Always |
| `enableViewStateMac="false"` in directive or `pages` | Shows intent to disable tamper protection. Patched .NET Framework releases (4.5.2 and later) reportedly override it. HIGH when the framework is not confirmed to be a patched build; MEDIUM once a patched build is confirmed. Either way recommend removing it |
| Hard-coded `machineKey` validation or decryption keys in Web.config | Secret in source; escalate to security review, do not repeat the key value |
| State-changing pages with no `ViewStateUserKey` | Missing CSRF mitigation; report as MEDIUM, escalate to security review |
| `Session("k")` used without `Nothing` check | NullReference after timeout or on a new session |
| Default read/write session on pages that only read or run long calls | Requests from one user serialize on the session lock; consider `EnableSessionState="ReadOnly"` |
| Non-serializable types with `StateServer` or `SQLServer` mode | Fails at runtime only; read `sessionState mode` |
| Per-page working state kept in Session | Breaks across browser tabs; prefer ViewState or the query string |

**Event handlers**

| Pattern | Why it matters |
|---|---|
| `OnClick="X"` where `X` is `Private` or missing | Compile or runtime failure; must be Protected or Public. `Friend` fails under `CodeBehind` (separate dynamic assembly) and works only under `CodeFile` |
| `Handles ctl.Click` with no `WithEvents` field, or markup control absent from the designer | Build error (undeclared control, `Handles` without `WithEvents`) or a `Nothing` control at runtime if the designer is stale; compare designer to markup, and only for controls the code references |
| Wired by both `OnClick=` and `Handles` | Handler runs twice |
| Handler ignores `Page.IsValid` when validators exist | Server-side validation sets `IsValid` but does not stop the handler, and client script can be bypassed or disabled, so invalid input reaches business or database code |
| Writes data without post-redirect-get or button disabling | Double submit repeats the write |
| `AddHandler` inside a `Not IsPostBack` block | Handler is lost on postback |

**Dynamic controls**

| Pattern | Why it matters |
|---|---|
| Created only when `Not IsPostBack` | Missing on postback, so values and events are lost. Create on every request, in Init |
| Created inside a handler | Exists for that response only; record the need and recreate it in Init next request |
| No explicit `ID`, or a changed creation order | Auto IDs shift and posted values or ViewState bind to the wrong control |
| Events wired only on the first request | Must be re-wired every request |
| User text placed in `LiteralControl` or `.Text` unencoded | Escalate (XSS); this skill does not analyze it further |

**Data binding**

| Pattern | Why it matters |
|---|---|
| Binding on every postback | Discards selection, edit state and page index, and repeats the query; guard it unless the control has `EnableViewState=False` |
| `AppendDataBoundItems="True"` rebound on postback | List items double |
| `SelectedValue` naming a value that is not in the final item list | `ArgumentOutOfRangeException`. Setting it before `DataBind` is supported (applied during the bind), but a manually added item list must exist first |
| `<%# Eval(...) %>` with no `DataBind` on the container | Renders empty |
| `Page.DataBind()` plus an explicit control `DataBind()` | The control binds twice |
| `DataSourceID` plus a code-side `DataSource` assignment | `InvalidOperationException` when the control binds (both are defined); normal-path HIGH |
| `DataSourceID` plus an explicit `DataBind()` call | Probable duplicate query; mark "needs runtime confirmation" |
| Paging, sorting or RowCommand handler that does not rebind | Grid shows old data, or empty with `EnableViewState=False` |

**Duplicate database calls**

1. List every call site, then compute the count for each traced scenario.
2. Flag a call only when its result is thrown away, repeated, or issued per row:

| Pattern | Count effect |
|---|---|
| Unguarded Load bind plus a handler rebind | Postback makes 2 reads; the first is wasted |
| Same lookup in master, page and user control Load | One per component |
| Loader called from both Init and Load, or Load and PreRender | Doubled |
| Query in `ItemDataBound` or `RowDataBound` | N+1 |
| Property getter that queries, used in several expressions | One per use; cache in a field |
| Deferred LINQ or `IQueryable` enumerated twice (`Count()` then bind) | Two queries |

3. Do not flag a re-read after a write; refreshing changed data is correct. Do not recommend caching for user-specific or frequently changing data without an invalidation plan.

### Step 5: Rate findings

| Severity | Meaning |
|---|---|
| HIGH | Lost or overwritten input, handler that never fires, normal-path exception, security control disabled, double write |
| MEDIUM | Duplicate reads on a hot path, session lock contention, measured large ViewState, stale display |
| LOW | Hygiene, minor weight, unmeasured ViewState size |

Use about 80% confidence for blocking findings. Only claims that depend on data volume, configuration outside the repository or runtime behavior are "needs runtime confirmation" and capped at MEDIUM. Failures that are statically certain (a non-serializable type under out-of-process session, a handler wired to a missing field) keep their full severity.

### Step 6: Report

Scale to the input: for one small page give the trace and findings only. For several pages add the inventory.

1. Scope and assumptions: files read, framework and language, directive and config settings, gaps.
2. Request traces: one row per scenario with `IsPostBack`, `Page_Load` behavior, handler, database calls.
3. Findings table: ID (WF-01...), severity, area, file:line, phase and request, trigger, impact, recommendation, confidence.
4. Escalations (security, domain) and not-checked items.
5. Final line: `Lifecycle analysis: <n> findings (H/M/L); database calls per request: GET=<a>, postback via <control>=<b>`.

## Validation

- [ ] Every finding cites a file and line you opened, and names the request (GET or postback via a named control) and the phase.
- [ ] Handler wiring was checked in both directions: markup to an accessible member, and `Handles` to a designer `WithEvents` field.
- [ ] Database counts come from traced call sites. Unreadable callees are marked "unresolved", not guessed.
- [ ] Config claims were verified in Web.config, and unverified defaults are named as assumptions.
- [ ] Each finding survived a re-read of the surrounding guards and settings.
- [ ] Runtime-only claims are labelled "needs runtime confirmation". Static analysis is not execution evidence; say so.
- [ ] A clean page yields zero findings; nothing was added to fill the table.
- [ ] Optional runtime confirmation, by Developer only: temporarily set `Trace="true"` in the page directive to see lifecycle order and ViewState size, or profile a development database. Revert it afterwards and never do it against production.
- [ ] After an implemented fix, re-trace the changed paths, confirm the counts or behavior changed as predicted, and run the build and markup check from `build-and-verify.instructions.md`.

## Common Pitfalls

| Pitfall | Solution |
|---|---|
| Flagging every missing `IsPostBack` guard | Some work must run every request: dynamic controls and `EnableViewState=False` binds |
| Passing dynamic controls because the first load works | Test the postback trace; that is where they vanish |
| Assuming `Page_Load` runs after handlers | It runs before; trace stale data from that fact |
| Treating UpdatePanel or Timer requests as not-postbacks | They are full lifecycles with `IsPostBack = True` |
| Counting a re-read after a write as a duplicate | Only unused, repeated or per-row reads count |
| Drifting into SQL tuning, business rules or a framework migration | Out of scope; list as an escalation |
| Treating a static page as defective | Report "not applicable" |

## Domain integration
Classify business impact. For affected business behavior, apply domain-analysis and follow domain governance and traceability requirements. Preserve this command or skill's original scope and read-only restrictions.
