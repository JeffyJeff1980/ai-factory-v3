<%@ Page Language="VB" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Non Registred &amp; Covered Calls - Holdings</title>
<style>
    *, *::before, *::after { box-sizing: border-box; }
    html, body { margin: 0; padding: 0; }
    body {
        background-color: #ffffff;
        color: #1f2328;
        font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
        font-size: 14px;
        line-height: 1.4;
    }
    button {
        font: inherit;
        color: inherit;
        cursor: default;
        margin: 0;
    }
    svg { display: block; flex: none; }

    .page { padding: 26px 28px 24px 28px; }

    /* Title row */
    .title-row { display: flex; align-items: center; gap: 8px; margin: 0 0 17px 0; }
    .title-row h1 { margin: 0; font-size: 16px; font-weight: 700; line-height: 24px; color: #1f2328; }
    .icon-btn {
        display: inline-flex; align-items: center; justify-content: center;
        width: 28px; height: 28px; padding: 0;
        background: transparent; border: 0; border-radius: 6px; color: #1f2328;
    }

    /* Tab row */
    .toolbar { display: flex; align-items: center; justify-content: space-between; gap: 16px; margin: 0 0 17px 0; }
    .tabs { display: flex; align-items: center; gap: 4px; }
    .tab {
        display: inline-flex; align-items: center; gap: 6px;
        height: 32px; padding: 0 16px;
        background: transparent; border: 0; border-radius: 6px;
        font-size: 14px; font-weight: 600; color: #1f2328;
    }
    .tab[aria-selected="true"] { background-color: #e8f0fe; color: #1a5fd0; }
    .tab-add { width: 32px; padding: 0; justify-content: center; margin-left: 4px; }
    .actions { display: flex; align-items: center; gap: 8px; }
    .pill {
        display: inline-flex; align-items: center; gap: 6px;
        height: 24px; padding: 0 12px;
        background: #ffffff; border: 1px solid #d0d5dd; border-radius: 12px;
        font-size: 12px; font-weight: 600; color: #1f2328; white-space: nowrap;
    }
    .pill[disabled] { color: #6b7280; border-color: #e4e7ec; background: #ffffff; }
    .pill-square {
        width: 20px; height: 24px; padding: 0 0 0 2px;
        justify-content: center; overflow: hidden;
        border-right: 0; border-radius: 8px 0 0 8px;
    }

    /* Table card */
    .card {
        border: 1px solid #d0d5dd; border-radius: 8px;
        background: #ffffff; overflow: hidden;
    }
    .scroll { overflow-x: auto; overflow-y: hidden; }
    .scroll:focus-visible { outline: 2px solid #1a5fd0; outline-offset: -2px; }
    table.holdings {
        border-collapse: collapse; table-layout: fixed;
        width: 1248px; min-width: 1248px;
    }
    .holdings th, .holdings td { padding: 0 8px; vertical-align: middle; white-space: nowrap; }
    .holdings thead th {
        height: 70px; padding-top: 6px; padding-bottom: 6px;
        font-size: 12px; font-weight: 500; line-height: 1.35; color: #5b616e;
        text-align: right; white-space: normal; vertical-align: middle;
        border-bottom: 1px solid #d0d5dd; background: #ffffff;
    }
    .holdings thead th.left { text-align: left; }
    .holdings thead th.center { text-align: center; }
    .holdings thead th.clip { overflow: hidden; white-space: nowrap; text-overflow: clip; text-align: left; padding-left: 8px; padding-right: 0; }
    .holdings tbody td, .holdings tfoot td { height: 33px; font-size: 14px; color: #1f2328; text-align: right; }
    .holdings tbody tr { border-bottom: 1px solid #e4e7ec; }
    .holdings tbody td.left { text-align: left; }
    .holdings tbody td.center { text-align: center; }
    .holdings td.expander, .holdings th.expander { text-align: center; padding: 0; }
    .holdings td.actions-col, .holdings th.actions-col { text-align: left; padding: 0 0 0 18px; }
    .expander-btn {
        display: inline-flex; align-items: center; justify-content: center;
        width: 24px; height: 24px; padding: 0;
        background: transparent; border: 0; border-radius: 4px; color: #1f2328;
    }
    .symbol { color: #1a5fd0; font-weight: 700; }
    .gain { color: #0a7d57; }
    .holdings tfoot td.total-label { font-weight: 700; text-align: left; }
    .holdings tfoot td { border-bottom: 0; }

    .sr-only {
        position: absolute; width: 1px; height: 1px; margin: -1px; padding: 0;
        overflow: hidden; clip: rect(0, 0, 0, 0); white-space: nowrap; border: 0;
    }
</style>
</head>
<body>
<div class="page">
    <div class="title-row">
        <h1>Non Registred &amp; Covered Calls</h1>
        <button type="button" class="icon-btn" aria-label="More options">
            <svg width="16" height="16" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><circle cx="3" cy="8" r="1.4" fill="currentColor" /><circle cx="8" cy="8" r="1.4" fill="currentColor" /><circle cx="13" cy="8" r="1.4" fill="currentColor" /></svg>
        </button>
    </div>

    <div class="toolbar">
        <div class="tabs" role="tablist" aria-label="Portfolio views">
            <button type="button" class="tab" role="tab" id="tab-summary" aria-selected="false">Summary</button>
            <button type="button" class="tab" role="tab" id="tab-holdings" aria-selected="true" aria-controls="holdings-panel">Holdings</button>
            <button type="button" class="tab" role="tab" id="tab-fundamentals" aria-selected="false">Fundamentals</button>
            <button type="button" class="tab" role="tab" id="tab-performance" aria-selected="false">Performance
                <svg width="14" height="14" viewBox="0 0 16 16" role="img" aria-label="Locked" focusable="false"><rect x="3" y="7" width="10" height="7.5" rx="1.5" fill="currentColor" /><path d="M5.2 7V5a2.8 2.8 0 0 1 5.6 0v2" fill="none" stroke="currentColor" stroke-width="1.6" /></svg>
            </button>
            <button type="button" class="tab tab-add" aria-label="Add tab">
                <svg width="14" height="14" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><path d="M8 2v12M2 8h12" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg>
            </button>
        </div>
        <div class="actions">
            <button type="button" class="pill" disabled>
                <svg width="12" height="12" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><path d="M2 14l.8-3.4L11.2 2.2a1.4 1.4 0 0 1 2 0l.6.6a1.4 1.4 0 0 1 0 2L5.4 13.2 2 14z" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round" /></svg>
                Edit View
            </button>
            <button type="button" class="pill">
                <svg width="12" height="12" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><path d="M8 2v12M2 8h12" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg>
                Add Holding
            </button>
            <button type="button" class="pill pill-square" aria-label="Sort order">
                <svg width="10" height="12" viewBox="0 0 10 12" aria-hidden="true" focusable="false"><path d="M2 5l3-3 3 3M2 7l3 3 3-3" fill="none" stroke="currentColor" stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round" /></svg>
            </button>
        </div>
    </div>

    <div class="card">
        <div class="scroll" id="holdings-panel" role="tabpanel" aria-labelledby="tab-holdings" tabindex="0">
            <table class="holdings">
                <caption class="sr-only">Holdings for Non Registred &amp; Covered Calls</caption>
                <colgroup>
                    <col style="width: 40px" />
                    <col style="width: 100px" />
                    <col style="width: 75px" />
                    <col style="width: 65px" />
                    <col style="width: 77px" />
                    <col style="width: 77px" />
                    <col style="width: 92px" />
                    <col style="width: 93px" />
                    <col style="width: 77px" />
                    <col style="width: 78px" />
                    <col style="width: 84px" />
                    <col style="width: 76px" />
                    <col style="width: 78px" />
                    <col style="width: 76px" />
                    <col style="width: 20px" />
                    <col style="width: 140px" />
                </colgroup>
                <thead>
                    <tr>
                        <th scope="col" class="expander"><span class="sr-only">Expand</span></th>
                        <th scope="col" class="left">Symbol</th>
                        <th scope="col" class="center">Status</th>
                        <th scope="col">Shares</th>
                        <th scope="col">Reg-Mkt Price</th>
                        <th scope="col">AC/Share</th>
                        <th scope="col">Total Cost (CA$)</th>
                        <th scope="col">Market Value (CA$)</th>
                        <th scope="col">Tot Div Income (CA$)</th>
                        <th scope="col">Day Gain UNRL (%)</th>
                        <th scope="col">Day Gain UNRL (CA$)</th>
                        <th scope="col">Tot Gain UNRL (%)</th>
                        <th scope="col">Tot Gain UNRL (CA$)</th>
                        <th scope="col">Realized Gain (%)</th>
                        <th scope="col" class="clip">Gain...</th>
                        <th scope="col" class="actions-col"><span class="sr-only">Actions</span></th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td class="expander">
                            <button type="button" class="expander-btn" aria-label="Expand row">
                                <svg width="12" height="12" viewBox="0 0 12 12" aria-hidden="true" focusable="false"><path d="M2.5 4.5L6 8l3.5-3.5" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" /></svg>
                            </button>
                        </td>
                        <td class="left"><span class="symbol">EASY.TO</span></td>
                        <td class="center">Open</td>
                        <td>9732</td>
                        <td>20.55</td>
                        <td>20.55</td>
                        <td>199,992.60</td>
                        <td>199,992.60</td>
                        <td>--</td>
                        <td class="gain">+2.14%</td>
                        <td class="gain">+4,184.74</td>
                        <td>0.00%</td>
                        <td>0.00</td>
                        <td>--</td>
                        <td></td>
                        <td class="actions-col">
                            <button type="button" class="icon-btn" aria-label="More actions">
                                <svg width="16" height="16" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><circle cx="8" cy="3" r="1.4" fill="currentColor" /><circle cx="8" cy="8" r="1.4" fill="currentColor" /><circle cx="8" cy="13" r="1.4" fill="currentColor" /></svg>
                            </button>
                        </td>
                    </tr>
                    <tr>
                        <td class="expander">
                            <button type="button" class="expander-btn" aria-label="Expand row">
                                <svg width="12" height="12" viewBox="0 0 12 12" aria-hidden="true" focusable="false"><path d="M2.5 4.5L6 8l3.5-3.5" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" /></svg>
                            </button>
                        </td>
                        <td class="left"><span class="symbol">VGRO.TO</span></td>
                        <td class="center">Open</td>
                        <td>17278</td>
                        <td>46.30</td>
                        <td>46.30</td>
                        <td>799,971.40</td>
                        <td>799,971.40</td>
                        <td>--</td>
                        <td class="gain">+0.89%</td>
                        <td class="gain">+7,083.98</td>
                        <td>0.00%</td>
                        <td>0.00</td>
                        <td>--</td>
                        <td></td>
                        <td class="actions-col">
                            <button type="button" class="icon-btn" aria-label="More actions">
                                <svg width="16" height="16" viewBox="0 0 16 16" aria-hidden="true" focusable="false"><circle cx="8" cy="3" r="1.4" fill="currentColor" /><circle cx="8" cy="8" r="1.4" fill="currentColor" /><circle cx="8" cy="13" r="1.4" fill="currentColor" /></svg>
                            </button>
                        </td>
                    </tr>
                </tbody>
                <tfoot>
                    <tr>
                        <td class="expander">
                            <button type="button" class="expander-btn" aria-label="Expand row">
                                <svg width="12" height="12" viewBox="0 0 12 12" aria-hidden="true" focusable="false"><path d="M2.5 4.5L6 8l3.5-3.5" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" /></svg>
                            </button>
                        </td>
                        <td class="total-label" colspan="3">Total Cash</td>
                        <td>0.00</td>
                        <td colspan="11"></td>
                    </tr>
                </tfoot>
            </table>
        </div>
    </div>
</div>
</body>
</html>
