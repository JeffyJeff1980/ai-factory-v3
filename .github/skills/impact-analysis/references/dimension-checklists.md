# Dimension search recipes

Read-only. Use the built-in search tools; PowerShell patterns below are for orientation. Record negative results. Search the whole repository including `.aspx`, `.ascx`, `.master`, `.ashx`, `.asmx`, `.config`, `.sql`, `.js`, `.rdl`, `.vbproj` and scripts, not only `.vb`.

## Technical

| Question | Where and what to search |
|---|---|
| Who calls a method | Symbol name in `*.vb`, `*.aspx`, `*.ascx`, `*.master`, `*.ashx`; markup expressions `<%# %>`, `<%: %>`, `OnClick=`, `OnItemCommand=`, `DataSourceID=` |
| Who implements or overrides | `Implements IName`, `Inherits Name`, `Overrides`, `MustInherit`; classes created by name in factories |
| Late-bound or string-based access | `CallByName`, `Activator.CreateInstance`, `Type.GetType`, `FindControl("..."`, `Session("..."`, `ViewState("..."`, `Application("..."`, `Cache("..."`, `Request.QueryString("..."`, `AppSettings("..."` |
| Project and assembly links | `ProjectReference`, `Reference`, `HintPath` in `.vbproj`; `bindingRedirect` and `assemblyIdentity` in `Web.config`; `.sln`; GAC or copy steps in deploy scripts |
| Public contract changes | Signature, `Optional` parameters, `ByRef`, return type, nullability, exceptions thrown, result ordering, enum numeric values persisted as integers, `Serializable` types stored in Session or ViewState |
| Configuration | `appSettings`, `connectionStrings`, `system.web` (`sessionState`, `machineKey`, `authentication`, `authorization`, `pages`, `compilation`), `location` blocks, `Web.*.config` transforms, `httpHandlers` and `httpModules` |

Depth: follow callers until entry points (pages, handlers, scheduled jobs, services, reports). Record how many levels were traced.

## Web Forms (beyond the lifecycle skill)

| Question | Search |
|---|---|
| Pages using a user control or master | Control `src=` and `tagPrefix` registrations (page and `Web.config` `pages/controls`), `MasterPageFile=`, `Master.`, `FindControl` on masters |
| Markup and code-behind agreement | `Inherits`, `CodeBehind`, designer `WithEvents` fields for every `runat="server"` ID |
| Control ID and `ClientID` consumers | `.js`, `.css`, `UpdatePanel` triggers (`ControlID=`), validators (`ControlToValidate=`), `ClientID` in script |
| Navigation and state contracts | `Response.Redirect`, `Server.Transfer`, `NavigateUrl`, `Web.sitemap`, menu data, QueryString keys, `Session` keys shared between pages |
| Runtime-compiled breakage | Recommend the markup check from `.github/instructions/build-and-verify.instructions.md`; a clean build does not cover markup |

## Database

| Question | Search |
|---|---|
| Where is an object used | Name in `*.vb`, markup (`SqlDataSource` `SelectCommand`, `CommandType`), `Web.config`, `.sql`, `.rdl`, job scripts, `.dtsx`; also names built from pieces |
| What does the object touch | Tables, views, functions, nested procedure calls, temp tables, dynamic SQL (`EXEC(`, `sp_executesql`), triggers on touched tables |
| How results are consumed | Column names (`Eval`, `DataField`, `reader("x")`), ordinals (`GetString(2)`, `reader(0)`), `INSERT ... EXEC` column lists, `DataTable` typed columns |
| How parameters are passed | `Parameters.Add`, `AddWithValue`, `SqlDataSource` parameters, optional versus required parameters, `@Return` and output parameters |
| Concurrency and transactions | `BeginTransaction`, `TransactionScope`, isolation level hints, `rowversion` or timestamp columns, lock hints, batch jobs overlapping interactive use |
| Performance | Implicit conversions from `AddWithValue` on string columns, catch-all `(@p IS NULL OR col = @p)` predicates, functions on filtered columns, per-row queries in loops or `RowDataBound`, large updates |
| Outside repository scripts | UNKNOWN. Recommend a DBA check (not run here): `sys.sql_expression_dependencies` or `sys.dm_sql_referencing_entities` for the object, a search of SQL Agent job step text and SSRS or SSIS definitions, and Query Store or plan cache for ad hoc callers. State that dynamic SQL and cross-database references are not fully captured |

## Integration

Search for `HttpClient`, `WebRequest`, `WebClient`, service references (`Service References`, `*.svcmap`, `system.serviceModel`), `.asmx`, `.svc`, `.ashx`, URLs in config, queue or file-share paths, `SmtpClient`, scheduled tasks and Agent job scripts, shared projects and DLLs, other applications' connection strings to the same database, shared `machineKey` or session store, deployment or release notes in `docs/`. A consumer proven only by a deployment script or document is CONFIRMED by that file; absence of a file is UNKNOWN.

## Security

| Area | Search |
|---|---|
| Authentication and authorization | `authorization` and `location` in `Web.config`, `User.IsInRole`, `Roles.`, ownership checks, `[PrincipalPermission]`, handlers in protected folders that rely on folder authorization only |
| Input validation and encoding | Server-side validation in handlers, `validateRequest`, `ValidateRequestMode`, `<%= %>` versus `<%: %>`, `Server.HtmlEncode`, `Literal.Text`, `Response.Write` |
| SQL construction | String concatenation or interpolation into SQL, `EXEC(` built from input, identifier concatenation; parameterized commands are acceptable |
| Sensitive data | `ViewStateEncryptionMode`, secrets in `Web.config` (cite key only), `customErrors`, detailed errors, personal data in `QueryString` or hidden fields |
| Session management | Session fixation (identifier unchanged after login), cookie flags, timeout, `Session.Abandon`, session ID written anywhere |
| Logging | Log calls with request bodies, credentials, tokens, session IDs, personal data, connection strings |

## Regression

| Question | Search |
|---|---|
| Tests that cover a symbol | Symbol name in test projects (`Test`, `Tests`, `UnitTest`, folders named `tests`); attributes `TestMethod`, `Test`, `Fact`, `TestCase`; UI tests that locate elements by ID, text, XPath or CSS selector |
| Tests that will break | Assertions on old values, old signatures, old column names, button or label text |
| No tests found | State it; recommend characterization tests for the changed behavior before editing |
| Documentation and support material | `docs/`, user guides, release notes, help text that quote labels, steps or values |
