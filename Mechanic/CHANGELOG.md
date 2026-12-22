# Changelog

All notable changes to the Mechanic in-game addons will be documented in this file. Headings show the `!Mechanic` bootstrap version first and the `Mechanic` main addon version second (the two are versioned separately). For the desktop tool, see [CHANGELOG.md](../CHANGELOG.md).

## [Unreleased]

Updated AceDB to r40 and AceConfigDialog to r94 from [Ace3](https://github.com/WoWUIDev/Ace3/tree/8767719942600158bd696f759391a6e0af8ad2b6) in the addon and template, and [LibDBIcon](https://www.wowace.com/projects/libdbicon-1-0) to r57 in the addon.

TOC versions are not bumped yet (`!Mechanic` 1.4.6, `Mechanic` 1.3.7); these entries ship with the next release.

### Added
- General profile setting **Open Window at Login** (`openOnLogin`, default on) to keep the main window initialized but hidden on login and `/reload` while preserving `/mech`, `/mech <tab>`, minimap toggle, background capture, and SavedVariables sync.
- API tab "Run Namespace" asks for confirmation first, then runs only the namespace's read-only APIs (`Get*`, `Is*`, `Has*`, `Unit*` and similar), in time-sliced steps so the client does not freeze.
- Performance tab column headers sort when clicked.
- API definitions were regenerated from Blizzard's Retail 12.1.7.71423 documentation (`Gethe/wow-ui-source` `live` @ `ff5f9e75ada8a1114ee161bf83b6ae7dcf80dd32`): 5,140 APIs across 260 namespaces (+660 added, -41 removed, 292 modified vs. the 12.0.1.64914 baseline of 4,521 APIs across 225 namespaces; previously 5,133 before the pipeline cleanup). Entries that were widget methods mis-keyed as global APIs and events mis-read as APIs remain excluded; only APIs marked `SecretArguments=NotAllowed` are classed as restricted (`AllowedWhenUntainted` APIs are normal).

### Changed
- Queue handling and API test reports now load from separate modules.
- Console print capture now post-hooks `print` with `hooksecurefunc` instead of replacing `_G.print`, so other addons' wrappers and taint behavior are unaffected. Output from AceConsole `:Print()` is still not captured.
- Tools tab panels are built once per addon instead of on every selection.
- Performance tab CPU column shows ms per second over the refresh window; the event-frequency option was removed.
- The API namespace export is scoped to the selected namespace.
- Synced the bundled FenUI library to its latest release (theme-switch refresh APIs and animation fixes; see `Mechanic/Libs/FenUI/CHANGELOG.md`).
- `/mech` help no longer lists the unimplemented `copy` command.

### Fixed
- The bootstrap and main addon check the last completed Lua and API IDs independently. A queued request left on disk stays suppressed after the other queue fills the 50-entry history.
- A failing callback from a registered addon is recorded in the Health Log and leaves that section at its previous value instead of aborting the whole hub sync. The Health Log is now filled by these failures.
- A malformed queue `target` fails closed in both the bootstrap and the main addon, so queued code is not run on a mismatched character or profile.
- Late addon registrations appear in the settings panel, and the settings entry opens the right category.
- The **Toggle Mechanic Panel** key binding works.
- Inspect: "Reset All" in Properties clears pending changes; property edits on protected frames are refused during combat; frame path resolution accepts numeric segments; stale detail sections no longer remain after selection changes.
- Errors tab: session dropdown and per-source counts.

## [1.4.6 / 1.3.7] - 2026-09-23

### Changed
- Adopted FenUI's Obsidian look: Inspect columns, toolbar and property headers use FenUI surface tokens instead of black overlays; headings are neutral so gold marks only the title, active tab, selection and focus.
- Blizzard scroll frames in Inspect and Performance are skinned with `FenUI:SkinScrollFrame` (thin thumb, no arrow buttons).
- The Inspect frame tree's selected node uses the FenUI row selection (gold wash + leading edge); the API nav keeps its translucent selection instead of an opaque fill.
- The Strata picker is a FenUI dropdown instead of Blizzard's stock menu button; the API "Safe" toggle is a quiet token-colored status chip.
- The status bar is a raised footer mirroring the title strip.
- All Blizzard font objects in Mechanic's UI now use FenUI's type scale (caption/small/body/title/display) instead of five ad-hoc sizes; muted helper text uses the muted text token instead of the grey "Disable" fonts. The Safe toggle is a rounded chip.
- Remaining gold labels (Console source filters, Tests/Performance/Tools titles, API detail headers) are neutral; gold stays on the window title, active tab, selection, focus and pick mode.

- Inspect columns (Hierarchy, Properties, Details, Watch List) share one header treatment; the empty Watch List explains how to add frames; Details labels are muted with bright values and lines have more air; collapse toggles are drawn chevrons; the tree's visibility icons use muted/dim tints instead of pure white.

### Fixed
- Inspect Properties stayed empty for the frame shown right after a reload (rows were built 0px wide before layout resolved).
- Inspect Properties rows (Width, Height, Alpha, ...) could render 0px wide and invisible on a section's first build.

## [1.4.5 / 1.3.6] - 2026-09-18

### Added
- WoW: Forever support. Both TOCs now declare Interface 16001 alongside Retail 120100.

## [1.4.4 / 1.3.5] - 2026-09-06

### Fixed
- Correct descending performance-table sorting, which could crash when opening the Performance tab.
- Add regression coverage for all sortable columns, both directions, ties, and varied input order.

## [1.4.3 / 1.3.4] - 2026-09-06

### Fixed
- Keep Lua/API queue execution bound to the selected character and profile, including delayed execution after profile changes.
- Align bootstrap result serialization with desktop reads and preserve errors from invalid snippets.
- Stop hidden performance polling, restore saved auto-refresh preferences, and correct the settings locale namespace.

### Added
- Save passive snapshots of Mechanic-owned ticker state and existing hub/UI timings for desktop diagnostics.
- Add offline queue, lifecycle, and overhead regression coverage.

### Changed
- Package the bootstrap and main addon as sibling folders with embedded libraries at their loaded paths; exclude development assets.
- Refresh addon setup and agent documentation for the bootstrap/main-addon layout and confirmed-reload workflow.

## [1.4.2 / 1.3.3] - 2026-08-10

### Fixed
- Restored BugGrabber event registration on current clients.
- Replaced the unavailable API namespace picker with the supported FenUI dropdown so the API tab builds correctly.
- Console timestamps now persist wall-clock time, and changing buffer capacity preserves the newest entries safely.
- API notes now persist independently from session-scoped test results.
- API parameter conversion handles both `bool` and `boolean` definitions consistently.
- API namespace statistics distinguish normal and restricted APIs.

### Changed
- Removed the generated 711 KB API registry; navigation and statistics now derive directly from the canonical definitions.
- Consolidated duplicate performance collection, sorting, API conversion, and module lifecycle code.

## [1.4.1 / 1.3.2] - 2026-08-10

### Changed
- Retail interface updated for WoW 12.1.0 (`## Interface: 120100`).
- Synced the bundled FenUI and LibStub libraries.

### Fixed
- Frame-environment helpers (`GetClientType`, `GetVersionString`, `GetInterfaceString`) fall back to the client's own build information when the FenCore method is missing.
- The environment header resolves the specialization name for both the current and legacy `GetSpecializationInfo` return shapes.
- Defensive `FenUI.Utils` method checks in `Utils.lua`.
- FenUI `MultiLineEditBox` hides its orphaned scroll child.

## [1.4.0 / 1.3.1] - 2026-01-04

### Added
- **Localization**: Complete HELP translations for 5 languages (Spanish, Italian, Korean, Portuguese, Russian) - ~550 new localized strings covering all in-game help content.
- **Combat Lockdown Documentation**: Added `mechanic:ignore-combat` suppression comments to intentional combat-safe UI operations in Inspect, MainFrame, and Utils modules.

### Fixed
- **Deprecated API**: Fixed `GetSpecializationInfo` to use modern `C_SpecializationInfo.GetSpecializationInfo` pattern in Utils.lua.
- **MCP Stability**: Removed `git.commit`, `git.tag`, and `release.all` from MCP server registration to prevent async subprocess hangs. Use CLI directly for git operations.

## [1.3.0] - 2026-01-01

### Changed
- Documentation overhaul, CI/CD pipeline, GitHub project setup.

## [1.2.4] - 2025-12-27

### Fixed
- **Property Editor UI Blanking**: Fixed a critical bug where FenUI input fields were not receiving their initial values. Added explicit `:SetText()` calls in the widget factory.
- **Data Persistence**: Fixed an issue where the property editor would wipe its history (original values and pending changes) during every UI refresh. History is now correctly preserved until a new frame is selected.
- **Scale Performance**: Removed the Scale slider to avoid UI lag caused by high-frequency layout re-calculations. Scale is now managed via a precise number input.
- **Focus Stability**: Improved logic to prevent focus loss during value entry.

## [1.2.3] - 2025-12-27

### Added
- **Phase 11: Live Frame Property Editor**:
  - Refactored Inspect tab to a 4-column layout: Tree | Properties | Details | Watch.
  - New **Properties** module with live editing for Geometry, Visibility, Layering, and Scale.
  - **Section Registry Pattern**: Allows easy extension of editable properties (prepares for FenUI integration).
  - **Input Widget Factory**: Standardized widgets for Number, Checkbox, Slider, Dropdown, and ColorPicker.
  - **DevTools Export**: Generate Markdown/Lua snippets of frame changes for AI agents and bug reports.
  - **Live Reset**: Revert all pending changes to their original state with one click.
  - **Collapsible Details**: Details column sections are now collapsible for better density.
  - **FenUI Detection**: Automatic badge indicator on FenUI-managed frames.

## [1.2.2] - 2025-12-26

### Added
- **Export All Errors**: The export button in the Errors tab now exports all errors in the currently selected category (e.g., specific addon or all sessions) instead of just the active error.

### Fixed
- **Console Crash**: Fixed a Lua error where `Console:OnEnable` attempted to call `RegisterCallback` on `MechanicLib` (which does not support it). Logging is now correctly handled via `Mechanic:OnLog` forwarding.
- **Theme Manager Syntax Error**: Fixed a critical syntax error in `ThemeManager.lua` (FenUI) that prevented the library from loading in certain environments.
- **Console Log Parameters**: Fixed a parameter mismatch in `Console:OnLog` that caused log messages to display incorrectly.

## [1.2.1] - 2025-12-26

### Fixed
- **Background Error Monitoring**: Fixed an issue where the Errors tab and minimap icon would not update if the tab had never been opened. Modules (Errors and Console) now initialize their background capture listeners immediately on addon enable.
- **UI Resilience**: Added defensive checks to ensure module initialization doesn't crash if called before the UI is fully created.

## [1.2.0] - 2025-12-25

### Added
- **Self-Registration (Dogfooding)**: Added a "Register Mechanic" toggle checkbox in the main frame footer. When enabled, !Mechanic registers itself via MechanicLib, appearing in its own Performance, Tools, and Tests tabs.
- **Persistent Health Log**: Internal errors and critical events are now logged to `MechanicDB.profile.healthLog` for persistent debugging across reloads.
- **Self-Diagnostics Tools**:
  - **View Health Log**: Export the internal error log via the high-elevation export dialog.
  - **Clear Health Log**: Wipe all entries from the persistent health log.
  - **Reset UI Position**: Reset the main frame to default size and center position.
- **Self-Tests**: Added database integrity, defaults validation, and UI module checks.
- **Self-Performance Metrics**: Console buffer usage, health log entry count, and watch list size.
- Implemented `MechanicLib:Unregister()` for clean addon deregistration.

### Changed
- Bumped MechanicLib to Minor 3.






## [1.1.9] - 2025-12-25

### Fixed
- Fixed UI rendering issues in the Performance tab where addon detail panels were blank on first load.
- Replaced Unicode characters in sort indicators and checkboxes with robust Blizzard atlases and text icons to fix display issues (boxes/missing icons).
- Fixed "Fechar" label on the Export dialog's close button by ensuring explicit text initialization.
- Refactored Performance addon detail frames to use the SplitNavLayout's content frame management for better lifecycle synchronization.
- Improved UI resilience in Performance tab with more descriptive empty states when metrics are unavailable.
- Filtered Performance addon list to only show currently loaded (active) addons, resolving clutter from disabled addons.
- Fixed legacy `IsAddOnLoaded` global call in Performance tab (switched to `C_AddOns.IsAddOnLoaded`).
- Critical UI crash on Performance tab due to missing localization entries.
- UI resilience: Switched to silent locale lookups to prevent future crashes if keys are missing.
- Fixed EasyMenu nil errors by adding defensive checks in FenUI.Utils.
- Fixed session dropdown values in Errors tab (now shows readable names instead of internal numbers).
- Restored missing keys in enUS locale.
- Fixed `attempt to call method 'HasCapability' (a nil value)` in Performance tab.
- Fixed `attempt to call method 'OnShow' (a nil value)` and `OnHide` errors during tab switching by adding defensive checks in MainFrame and refactoring module lifecycles.
- Resolved numerous linting warnings (W113/W122) in FenUI core and widgets for better stability.
- Fixed critical syntax error in MainFrame.lua introduced during refactoring.

## [1.1.8] - 2025-12-25

### Changed
- Refactored UI to use FenUI widgets.
Consolidated utilities into FenUI.Utils.
Fixed hardcoded strings and added localization keys.
Synced libraries to latest versions.
Midnight compatibility verified.

## [1.1.7] - 2025-12-25

### Changed
- - Implemented dynamic minimap icon based on error state.
- Updated LibDBIcon-1.0 to modern version (Minor 55).
- Fixed Performance tab export overlapping table view.
- Fixed MultiLineEditBox text selection and scrolling issues.
- Optimized Inspect Watch list by switching from OnUpdate to Ticker.
- Cleaned up API definitions for Midnight 12.0 compatibility.

## [1.1.6] - 2025-12-25

### Added
- **Utility Consolidation (Round 2)**: Further consolidated UI and formatting logic across API and Inspect modules.
- Added `Mechanic.Utils:GetOrCreateWidget()` generic UI factory to eliminate repeated boilerplate.
- Added `Utils:FormatValue()` with support for table serialization, field filtering, and secret value detection (standardized across Test Bench and Inspector).
- Added `Utils:SafeCall()` helper for safe API execution with multiple return values.
- Added `Utils:ShowMenu()` wrapper for Blizzard's EasyMenu.
- Added `Utils:ResolveFrameOrTable()` to centralize string-to-object resolution.
- Added `Utils.Colors.Impact` for standardized API impact highlighting.

### Fixed
- **Inspect**: Fixed layout issues in property details where text height wasn't correctly accounted for. Improved table inspection by using the new unified serializer.
- **API**: Standardized parameter input creation and example menu handling.

### Changed
- Refactored `API.lua`, `Inspect.lua`, and `InspectDetails.lua` to remove local helper redundancy.

## [1.1.6] - 2025-12-24

### Added
- **Phase 9: API Database Automation**:
  - Integrated 3,000+ Midnight-affected and restricted APIs via automated discovery.
  - Implemented lazy-loading architecture with namespace-specific files and a central registry.
  - Added real-world usage examples from hundreds of addons to the Test Bench parameter presets.
  - Automates "Protected" status detection for APIs that cannot be called in combat.

## [1.1.5] - 2025-12-23

### Changed
- Added unified Inspect tab with frame tree, detailed property inspection, and live-updating watch list with pick mode. Updated MechanicLib to 1.1 Minor 2 with new watch list APIs.

## [1.1.4] - 2025-12-23

### Changed
- Added Phase 7: API Test Bench for WoW API exploration and Midnight secret value detection. Includes organized API categories, parameter presets, and batch testing support.

## [1.1.0] - 2025-12-23

### Changed
- Phase 6: Extensibility Framework - Standardized SplitNavLayout, new Tools tab for registered addon diagnostics, and Performance sub-metrics support.

## [1.1.0] - 2025-12-23

### Changed
- Phase 5 Complete: Enhanced console category colors (purple for [Secret]), rich test details with status-colored icons, and clean plain-text copy logic. Fixed multiple performance bottlenecks in loops.

## [1.0.0] - 2025-12-23

### Changed
- Initial stable release. Completed Phase 4 (Migration) and consolidated development hub features including Console, Error monitoring (BugGrabber), Test execution (MechanicLib), and Performance metrics. Improved UI with FenUI StatusRow/MultiLineEditBox and fixed various race conditions and layering issues. Added support for ActionHud and WimpyAuras integration.

[Unreleased]: https://github.com/Falkicon/Mechanic/compare/v1.4.6...HEAD
[1.4.6 / 1.3.7]: https://github.com/Falkicon/Mechanic/compare/v1.4.5...v1.4.6
[1.4.5 / 1.3.6]: https://github.com/Falkicon/Mechanic/compare/v1.4.4...v1.4.5
[1.4.4 / 1.3.5]: https://github.com/Falkicon/Mechanic/compare/v1.4.3...v1.4.4
[1.4.3 / 1.3.4]: https://github.com/Falkicon/Mechanic/compare/v1.4.2...v1.4.3
[1.4.2 / 1.3.3]: https://github.com/Falkicon/Mechanic/compare/v1.4.1...v1.4.2
[1.4.1 / 1.3.2]: https://github.com/Falkicon/Mechanic/compare/v1.4.0...v1.4.1
[1.4.0 / 1.3.1]: https://github.com/Falkicon/Mechanic/compare/v1.3.0...v1.4.0
