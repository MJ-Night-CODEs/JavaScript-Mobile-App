# Glass Sidebar Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the flat navigation drawer with a frosted glass sidebar (phones) and an expanding glass icon bar (600dp and wider).

**Architecture:** The shell owns all sidebar state (open, page, fold). Phones keep `Scaffold.drawer`, so edge swipe, focus and Back keep working, with a transparent `Drawer` around the glass panel. Wide screens draw the bar in the body beside the content. Both use the same panel widget.

**Tech Stack:** Flutter 3.50.3, Riverpod 3, no new packages.

**Spec:** docs/superpowers/specs/2026-12-21-glass-sidebar-design.md

## Global Constraints
- Icon bar at width >= 600dp only; phones keep full content width.
- Every current menu item stays reachable.
- Text contrast >= 4.5:1 on the glass, whatever is behind it. Solid panel in high contrast.
- Touch targets >= 48dp; labels for screen readers.
- `MediaQuery.disableAnimationsOf` makes every sidebar animation instant.
- Back: second page -> menu -> closed -> Dashboard -> exit.

## Review Focus
1. Rotating phone to landscape with the menu open: no crash, and Back must not leave the app (Task 4).
2. 2.0x text on a 320dp phone: no overflow, items reachable (Task 3).
3. Short landscape screen (about 390dp high): every bar and panel item reachable (Task 4).
4. Opening a level while a search is typed or the list is scrolled: search clears and the level is on screen (Task 1).
5. "Remove animations" on: the panel, pages and fold jump to their end state (Task 3).

### Task 1: Curriculum requests
**Files:** Create `lib/features/learning/application/curriculum_request.dart`; modify `curriculum_screen.dart`; test `test/widget/curriculum_request_test.dart`.
**Produces:** `curriculumRequestProvider` (`NotifierProvider<CurriculumRequestController, CurriculumRequest?>`) with `openLevel(CurriculumLevel)`, `openSearch()`, `consumed(int serial)`.
- [ ] Failing tests: `openLevel(level5Events)` before and after the screen exists shows a level 5 lesson, clears typed search; `openSearch()` focuses the search field.
- [ ] Implement, run, commit.

### Task 2: Glass building blocks
**Files:** Create `lib/features/navigation/presentation/glass/glass_style.dart` (`GlassStyle.of(context)`: tint, border, text, muted text, pill colors), `glass_surface.dart` (`GlassSurface({radius, child})`), `gliding_highlight.dart` (`GlidingHighlight({selected, child})`, `GlidingTarget({id, child})`); test `test/widget/glass_style_test.dart`.
- [ ] Failing test: text and muted text reach 4.5:1 over black, white, brand and code backgrounds, light and dark, plain and on the pill.
- [ ] Implement, run, commit.

### Task 3: Panel
**Files:** Create `lib/features/navigation/domain/app_destination.dart` (enum moved from the shell), `lib/features/navigation/presentation/glass_sidebar_panel.dart`; modify `app_shell_screen.dart`; test `test/widget/glass_sidebar_test.dart` and the existing navigation test (phone size).
**Produces:** `SidebarPage { menu, support }`, `SidebarActions` (all callbacks), `GlassSidebarPanel({current, page, levelsOpen, completedCount, averageMastery, actions})`.
- [ ] Failing tests at 412x892: fold shows levels and a level opens it; Support page slides in and Back returns to the menu, then closes, then exits; night switch saves dark then light; 320dp at 2.0x text has no overflow; no pending frames after one pump with animations removed.
- [ ] Implement, run, commit.

### Task 4: Icon bar
**Files:** Create `lib/features/navigation/presentation/glass_sidebar_rail.dart` (`GlassSidebarRail`, same inputs plus `expanded`, `onExpandedChanged`); modify `app_shell_screen.dart`; extend `glass_sidebar_test.dart`.
- [ ] Failing tests: at 1280x800 no menu button, icons navigate by tooltip, bar does not overlap the content, expand / tap outside / Back collapse; at 850x390 every item is reachable; rotating with the drawer open does not throw and keeps page state.
- [ ] Implement, run, commit.

### Task 5: Devices and docs
- [ ] `flutter analyze` and all tests clean.
- [ ] Emulators, one at a time: small phone, normal phone, tablet, Android 9; portrait and landscape; light and dark; screenshots reviewed.
- [ ] Update README.md and PROGRESS.md, commit.
