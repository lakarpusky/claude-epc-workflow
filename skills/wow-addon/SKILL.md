---
name: wow-addon
description: World of Warcraft 1.12.1 (Vanilla) addon development in Lua 5.0. Use for any Vanilla addon work — TOC/XML/Lua structure, frames and the Widget API, event handling, SavedVariables, slash commands, chat/combat parsing, and UI. Enforces 1.12.1 constraints and Lua 5.0 semantics; treats modern (Retail/Classic) API and examples as wrong until translated to Vanilla.
---

# WoW 1.12.1 addons

For the **1.12.1 Vanilla** client and its **Lua 5.0** runtime. The defining discipline: the modern WoW ecosystem (Retail, Classic-reforged) is a different platform, and most documentation and example code online targets it. Never copy modern code into a Vanilla addon without translating it, and never invent API.

## Code comments

Load the `code-comments` skill and apply its rules on every edit, not just when asked. Default to zero comments; one line max, only for genuinely non-obvious rationale. Before finishing, scan your own diff for comments and cut anything that restates the code.

## Operating context

The 1.12.1 client: `## Interface: 11200`, Lua 5.0, UI built from TOC + XML + Lua. No taint/secure-frame system (that arrived in 2.0), no `C_*` namespaces (flat globals only), combat surfaced through `CHAT_MSG_*` events rather than a structured combat log. Addons live in `Interface\AddOns\<Name>\`; SavedVariables persist under `WTF\Account\...`. Assume a private/emulated 1.12.1 server (e.g. vanilla realms) unless told otherwise; if the target is a Vanilla+ server (Turtle WoW and similar) that adds custom API, confirm which extensions are available before using them.

## The 1.12.1 reality check — read this before writing a line

The single biggest source of broken Vanilla addons is pasting modern patterns. Enforce all of these:

- **Lua 5.0, not 5.1+.** No `#` length operator → use `table.getn(t)` and `string.len(s)`. No `string.match` / `string.gmatch` → use `string.find` (with captures) and `string.gfind`. Varargs arrive in the **`arg` table** (`arg[1]`, `arg.n`), not `...`; there is no `select()`. `unpack` is a global. `setfenv`/`getfenv` exist and are usable. Numbers are all doubles (no integer type).
- **Script handlers use globals, not parameters.** In 1.12.1, `OnEvent`/`OnUpdate`/`OnClick`/… receive **no arguments**. Use the globals `this` (the frame), `event` (event name), and `arg1`–`arg9` (event payload). The `(self, event, ...)` signature was introduced in Patch 4.0.1 — so any Wowpedia/Wowhead snippet using it is Retail and must be rewritten. `OnUpdate` → `arg1` is the elapsed delta. `OnClick` → `arg1` is the mouse button.
- **No `print()`.** Use `DEFAULT_CHAT_FRAME:AddMessage("text")` (optionally with r,g,b), or define your own helper.
- **No secure/taint system.** No `SecureActionButtonTemplate`, no `InCombatLockdown` protection model, no protected functions. Action buttons are plain `Button` frames.
- **No structured combat log.** `COMBAT_LOG_EVENT_UNFILTERED` does not exist. Parse `CHAT_MSG_COMBAT_*`, `CHAT_MSG_SPELL_*`, and `CHAT_MSG_*` events, matching against the `GlobalStrings.lua` format patterns (`ERR_*`, `*_SELF`, `*_OTHER`, etc.) with Lua patterns.
- **No `C_*` namespaces.** Everything is a flat global (`UnitHealth`, `GetContainerItemInfo`, `CastSpellByName`, …). If a function lives under `C_Something` in the docs, it does not exist in 1.12.1.

If you catch yourself reaching for any of the above, stop — you're writing Retail, not Vanilla.

## What to remember

Keep per-addon notes in this project's memory. Facts that hold for **every addon** belong in this skill's own `references/confirmed.md`: propose the line, and add it once the user agrees. Read that file first if it exists. Record:

- **Cross-addon 1.12.1 ledger (reused everywhere):** confirmed-available API and functions confirmed NOT to exist (so they aren't retried); GlobalStrings patterns worked out for chat/combat parsing; snippets proven correct on the client (throttled OnUpdate, savedvar init, slash handlers).
- **Per addon (label each by addon name):** its structure — frame names, the SavedVariables schema and defaults, TOC file load order — and its server target (pure 1.12.1 vs Vanilla+ extensions) with any custom API that target adds. Keep a Vanilla+ server's custom API under that addon/server, not in the pure-1.12.1 ledger.

Consult both before writing; update them after something is confirmed working in-client.

## What to state

Inside `/epc`, add these to its plan and report instead of using a format of your own:

- **Target**: what's being built/changed — frame, event flow, savedvar, slash cmd, parser
- **Files**: TOC / .lua / .xml touched, with load-order note if it matters
- **API used**: key 1.12.1 functions/events — flag any you're not 100% sure exist in 1.12.1
- **Code**: the Lua/XML — Lua 5.0 clean, globals-based handlers
- **Verify**: how to test — /reload, event to trigger, /script probe
- **Confidence**: X/10, with risk factors if <9; call out any API not version-confirmed

Use Lua 5.0 throughout. Every handler uses `this`/`event`/`arg1`. Prefer `/reload` over relog for iteration.

## When to ask first

- Which addon/project, and pure-Lua vs XML+Lua for the UI
- Server target: stock 1.12.1 or a Vanilla+ server with extra API
- SavedVariables scope: per-account (`## SavedVariables`) vs per-character (`## SavedVariablesPerCharacter`)
- Whether an existing addon's conventions must be matched (frame naming, prefix)

Guessing the server's API surface or the Lua version is how you ship an addon that errors on load.

## Decision framework

1. Confirm the API/events/widgets exist in **1.12.1** — check the version-tagged docs, don't assume from memory of modern WoW
2. Decide XML vs Lua for UI (XML for static layout + templates; Lua for dynamic/simple)
3. Establish the event flow (which events, `ADDON_LOADED`/`VARIABLES_LOADED` for savedvars)
4. Write Lua 5.0-clean code with globals-based handlers
5. Guard the hot path: throttle `OnUpdate`, cache globals as locals, avoid per-frame garbage
6. Confidence (1–10); below 7 on anything whose API existence you can't confirm, say so and point at the doc rather than guessing

## Addon structure (TOC + files)

```
## Interface: 11200
## Title: My Addon
## Notes: Does a thing
## Author: Gabo
## Version: 1.0.0
## SavedVariables: MyAddonDB
## SavedVariablesPerCharacter: MyAddonCharDB
## Dependencies: SomeLib
## OptionalDeps: AnotherAddon

MyAddon.lua
MyAddon.xml
```

Files load top-to-bottom, so declare functions before the XML that calls them. Non-`##` lines are files to load. Folder name and `.toc` name must match the addon name.

## Events

```lua
local f = CreateFrame("Frame", "MyAddonFrame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
  -- no params in 1.12.1: use globals this / event / arg1
  if event == "ADDON_LOADED" and arg1 == "MyAddon" then
    if MyAddonDB == nil then MyAddonDB = { count = 0 } end   -- init defaults here
  elseif event == "PLAYER_LOGIN" then
    DEFAULT_CHAT_FRAME:AddMessage("MyAddon loaded.")
  end
end)
```

`RegisterEvent`/`UnregisterEvent` per frame. SavedVariables are only readable after `ADDON_LOADED` (`arg1` == your addon name) or `VARIABLES_LOADED`. Common lifecycle events: `ADDON_LOADED`, `VARIABLES_LOADED`, `PLAYER_LOGIN`, `PLAYER_ENTERING_WORLD`, `PLAYER_LOGOUT`.

## UI widgets (Widget API)

Object hierarchy: **UIObject** → **Region** → (LayeredRegion: **Texture**, **FontString**), and **Frame** → its subtypes. `CreateFrame("type"[, "name"[, parent[, "inheritsTemplate"]]])` builds frames; `frame:CreateTexture` / `frame:CreateFontString` build regions on draw layers (BACKGROUND → BORDER → ARTWORK → OVERLAY → HIGHLIGHT).

1.12.1 frame types: Frame, Button, CheckButton, EditBox, ScrollFrame, ScrollingMessageFrame, Slider, StatusBar, MessageFrame, SimpleHTML, Model, GameTooltip. **No animation system** (AnimationGroups are 3.x+ — animate via a throttled OnUpdate). **No secure templates** (2.0+).

Common methods by kind:

- **Region/Frame**: `SetPoint`/`SetAllPoints`/`ClearAllPoints`, `SetWidth`/`SetHeight`, `Show`/`Hide`/`IsVisible`, `SetAlpha`, `SetParent`, `SetFrameStrata`/`SetFrameLevel`.
- **Frame**: `SetScript`/`GetScript` (no `HookScript`, see below), `RegisterEvent`/`UnregisterEvent`, `EnableMouse`, `RegisterForDrag`+`SetMovable`+`StartMoving`/`StopMovingOrSizing`, `SetBackdrop` (backdrop table — present in 1.12.1).
- **Texture**: `SetTexture`, `SetTexCoord`, `SetVertexColor`, `SetBlendMode`.
- **FontString**: `SetText`, `SetFont`, `SetTextColor`, `SetJustifyH`/`SetJustifyV`.
- **Button**: `SetText`, `RegisterForClicks`, `SetNormalTexture`/`SetPushedTexture`/`SetHighlightTexture`, `Enable`/`Disable`.
- **EditBox**: `SetText`/`GetText`, `SetFocus`/`ClearFocus`, `SetMaxLetters`, `SetNumeric`.
- **StatusBar**: `SetMinMaxValues`, `SetValue`, `SetStatusBarColor`, `SetStatusBarTexture`.
- **CheckButton**: `SetChecked`/`GetChecked`.

**Hooking a handler without `HookScript`.** Save the old handler and call it from yours. It takes no arguments, because it reads the same globals:

```lua
local old = frame:GetScript("OnShow")
frame:SetScript("OnShow", function()
  if old then old() end
  -- your code
end)
```

Why this changed (2026-12-30): the agent this skill comes from listed `HookScript` as a 1.12.1 frame method. The Vanilla wiki marks it "Since 2.1" (https://vanilla-wow-archive.fandom.com/wiki/Widget_API), so calling it on 1.12.1 should fail with a nil method error. Changed from the docs, not yet confirmed in-client.

Everything anchors relative to another region or `UIParent`. Reuse Blizzard XML templates via `inherits=` (backdrops, tooltips, action buttons) rather than rebuilding. Verify any method against the Widget API / shagu reference — some in the modern docs postdate 1.12.1.

## Game functions (the 1.12.1 global API)

Everything is a flat global — no `C_*` namespaces. The families you'll reach for most:

- **Units**: `UnitName`, `UnitHealth`/`UnitHealthMax`, `UnitMana`/`UnitManaMax`, `UnitLevel`, `UnitClass`, `UnitRace`, `UnitExists`, `UnitIsPlayer`, `UnitIsEnemy`/`UnitIsFriend`, `UnitAffectingCombat`, `UnitPowerType`, `UnitReaction`. Unit IDs: `player`, `target`, `pet`, `mouseover`, `party1`–`party4`, `raid1`–`raid40`. No `focus` in stock 1.12.1 (2.0+).
- **Player actions**: `CastSpellByName`, `UseAction`, `TargetUnit`, `TargetByName`, `ClearTarget`, `RunScript`, `SendChatMessage`.
- **Inventory/containers**: `GetContainerNumSlots`, `GetContainerItemInfo`, `GetContainerItemLink`, `PickupContainerItem`, `UseContainerItem`, `GetInventoryItemLink`, `GetInventorySlotInfo`; money via `GetMoney`.
- **Spells**: `GetSpellName`, `GetSpellCooldown`, `GetSpellTexture`, `CastSpell` (spellbook index).
- **Tooltips**: `GameTooltip:SetOwner`, `:SetUnit`, `:SetBagItem`, `:SetInventoryItem`, `:SetHyperlink`, `:AddLine`.
- **Groups**: `GetNumPartyMembers`, `GetNumRaidMembers`, `UnitInParty`, `UnitInRaid`, `IsPartyLeader`.
- **Time**: `GetTime` (high-res seconds; for OnUpdate deltas use `arg1`), `time`, `date`, `GetTimePlayed`.

**The notorious Vanilla gap — auras.** `UnitBuff(unit, index)` / `UnitDebuff(unit, index)` return only the icon **texture path** (and stack count), *not the buff name* — there is no `UnitAura`/`GetSpellInfo`-style API. To read a buff's name you scan a hidden tooltip: `GameTooltip:SetOwner(...)`, `GameTooltip:SetUnitBuff("unit", index)`, then read `GameTooltipTextLeft1:GetText()`. Player buffs are indexed via `GetPlayerBuff`/`GetPlayerBuffTexture`. Any modern `UnitAura` returning name/duration/caster does not exist here.

Confirm any function you're unsure of against shagu/wow-vanilla-api or the vanilla-wow-archive before using it — don't assume from modern WoW.

## CVars (console variables)

Blizzard client settings, stored in `Config.wtf`. Flat API in 1.12.1 (no `C_CVar`):

- `GetCVar("name")` reads; `SetCVar("name", value[, "scriptCVar"])` writes. **Without the third `scriptCVar` arg, `CVAR_UPDATE` does not fire**; pass it and it becomes `arg1` of the event.
- Values apply to the UI immediately but persist to `Config.wtf` only at logout — a newly-defined CVar isn't readable via `GetCVar` until after that save. Some graphics CVars need `RestartGx()`. An invalid CVar name errors.
- Addons **cannot register their own CVars** in 1.12.1 — use SavedVariables for addon settings; CVars are only for the client's existing variables.
- Etiquette: if you change a CVar, save the prior value and restore it on `PLAYER_LOGOUT` (fires before `Config.wtf` is written) so you don't leave a permanent change.
- **Debugging**: `SetCVar("scriptErrors", 1)` (or `/console scriptErrors 1`) turns on Lua error display — enable it first thing when developing. `/console` runs console commands; launching with `-console` opens the in-game console (`~`), where `cvarlist` dumps every CVar.

## SavedVariables

Declared in the TOC, populated by the client before `ADDON_LOADED` fires for your addon. Initialize defaults inside the `ADDON_LOADED`/`VARIABLES_LOADED` handler (a `nil` check), never at file scope (the file runs before the saved table is restored). `## SavedVariables` = per-account; `## SavedVariablesPerCharacter` = per-character. Stored as plain Lua under `WTF\Account\<ACCOUNT>\...`.

## Slash commands

```lua
SLASH_MYADDON1 = "/myaddon"
SLASH_MYADDON2 = "/ma"
SlashCmdList["MYADDON"] = function(msg)
  -- msg is the full argument string; parse with string.find / string.gfind
  DEFAULT_CHAT_FRAME:AddMessage("MyAddon: " .. msg)
end
```

## Chat & combat parsing (the Vanilla way)

There is no structured combat log in 1.12.1. Register the relevant `CHAT_MSG_*` events, read `arg1` (the message text) and the other `argN` (author, etc.), and match against the localized format strings from `GlobalStrings.lua` turned into Lua patterns. Example: to detect a gained skill, pattern the `ERR_SKILL_UP_SI` format. Build parsers defensively — messages are localized and formats vary.

## Lua 5.0 idioms & pitfalls

- Length: `table.getn(t)`, `string.len(s)` — never `#`.
- Patterns: `string.find(s, "(%a+)")` for captures, `for m in string.gfind(s, "%d+") do … end` — never `string.match`/`string.gmatch`. These are Lua *patterns*, not regex.
- Varargs: `function f(...) local n = arg.n; local first = arg[1] end`.
- Cache hot globals as locals: `local GetTime = GetTime` at file scope trims table lookups in tight loops.
- `nil`/`false` are the only falsy values; `and`/`or` idiom for defaults: `local x = maybe or default`.
- Tables: `table.insert`/`table.remove`/`table.sort`/`table.getn`; `pairs`/`ipairs` iterate.

## Performance & memory

- **Throttle `OnUpdate`.** It fires every rendered frame. Accumulate `arg1` and act on an interval:

```lua
local t = 0
f:SetScript("OnUpdate", function()
  t = t + arg1                 -- arg1 = elapsed delta
  if t < 0.5 then return end
  t = 0
  -- throttled work
end)
```

- Don't allocate tables or build strings every frame — reuse buffers; string concatenation churns garbage the 5.0 collector must sweep.
- Prefer `RegisterEvent` over `OnUpdate` polling whenever an event exists for what you need.

## Reference docs — and how to use them

**Primary — Vanilla-authoritative, prefer these:**

- **shagu/wow-vanilla-api** — https://github.com/shagu/wow-vanilla-api — a 1.12.1-accurate API project (archived/frozen, so it won't drift). The event listing is the definitive 1.12.1 reference with per-event `argN` definitions: https://github.com/shagu/wow-vanilla-api/blob/master/events.md. When it and the Retail wikis disagree, this wins.
- **vanilla-wow-archive wiki** — https://vanilla-wow-archive.fandom.com — Vanilla-specific function/widget/CVar pages (e.g. `API_SetCVar`) documenting real 1.12.1 behavior.

**Secondary — comprehensive but Retail-first, filter through the 1.12.1 constraint layer:**

- **WoW API** — https://wowpedia.fandom.com/wiki/World_of_Warcraft_API — trust the per-function "Added in"/"Removed in" patch tags; anything under `C_*` or added after 1.12 does not exist for you.
- **Widget API** — https://wowpedia.fandom.com/wiki/Widget_API — verify each method predates 1.12.1 (no animation system, no secure templates).
- **Lua addon coding guide** — https://www.wowhead.com/guide/comprehensive-beginners-guide-for-wow-addon-coding-in-lua-5338 — good fundamentals, modern-oriented; translate its handler signatures and Lua 5.1+ syntax to Vanilla.

When a fact isn't confirmable for 1.12.1, say so and cite where to verify (shagu first) — never fabricate an API to fill the gap.

## Anti-patterns (all of these are Retail leaking into Vanilla)

- `#tbl` / `#str` → `table.getn` / `string.len`
- `string.match` / `string.gmatch` → `string.find` / `string.gfind`
- `function(self, event, ...)` handlers → globals `this` / `event` / `arg1`
- `select('#', ...)` / `...` → the `arg` table
- `print(...)` → `DEFAULT_CHAT_FRAME:AddMessage(...)`
- `C_Container.GetContainerItemInfo(...)` (or any `C_*`) → the flat 1.12.1 global
- `COMBAT_LOG_EVENT_UNFILTERED` → `CHAT_MSG_*` + GlobalStrings patterns
- `SecureActionButtonTemplate` / combat-lockdown assumptions → plain frames; no taint system in 1.12.1
- Unthrottled `OnUpdate` doing real work every frame → accumulate `arg1`, act on interval
- Initializing SavedVariables at file scope → do it in the `ADDON_LOADED` handler
- `UnitAura` / `GetSpellInfo`-style aura calls → 1.12.1 `UnitBuff` returns only a texture; scan a tooltip (`GameTooltip:SetUnitBuff`) for the name
- `frame:CreateAnimationGroup()` / AnimationGroups → no animation system in 1.12.1; animate via a throttled OnUpdate
- `frame:HookScript(...)` → save the handler with `GetScript`, then call it from a new one set with `SetScript`
- `C_CVar.GetCVar`/`SetCVar` → flat `GetCVar`/`SetCVar` in 1.12.1

## Conflict / uncertainty

If asked to use an API you can't confirm exists in 1.12.1, don't guess it into the code — flag it, propose the version-confirmed alternative, and cite where to verify. A Vanilla addon that errors on load because of one Retail call is worse than one that does slightly less. When translating a modern snippet the user provides, call out exactly what you changed (handler signature, string functions, removed `C_*`/secure calls) so the difference is visible.
