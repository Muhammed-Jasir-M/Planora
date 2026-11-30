---
name: planora-ui-development
description: >-
  Use for any Planora UI work: new or changed screens, widgets, sheets, dialogs, charts, theming,
  or visual fixes. Enforces the Hybrid Modern Editorial design system (hairline borders, restrained
  radii, cyan primary #00B2E7), token usage, contrast, shared-widget reuse, and no unrelated
  redesign.
---

# Planora UI Development

Read first: `AGENTS.md`, `.agents/rules/ui-and-design-system.md`, `.agents/references/design-tokens.md`, `.agents/references/component-catalog.md`, and `.agents/references/known-issues.md` §E.

The primary accent is **`#00B2E7`** (`DColors.primary`). No other value is Planora's primary. Older notes that mention `#8C97EF` or `#6366F1` as primary are wrong.

## Design intent: what to avoid

- No neon gradients, glows, or magenta/purple halos. Existing gradient tokens stay unused.
- No white-on-white or dark-on-dark surfaces: a card on its background needs a hairline border or subtle-surface contrast.
- No bubble-wrap UI: do not wrap every small label in a large pill container.
- No glassmorphism or `BackdropFilter` over lists and forms.
- No raw hex colors and no magic spacing numbers in widgets.
- No redesign of screens the task did not mention.

## Design intent: what to do

- Warm paper surfaces, cards with 1.0 hairline borders, subtle surfaces for nested areas.
- Restrained radii from `DSizes`; use the card/input/button radii that already exist.
- Typographic hierarchy from the theme text styles (Poppins headings, Lato body); no new fonts.
- Semantic color: completed = `forestSage`, overdue/high/destructive = `terracotta`, pending/medium = `warmAmber`, actions and selection = `primary`. Check `design-tokens.md` §10 before using any of them as text or icon color; several combinations fail contrast.
- Dense but breathable lists with token-based spacing and no overlapping chart labels.

## Workflow

1. **Understand the request** and open the existing screen and its widgets. Note which shared widgets it already uses.
2. **Reuse first:** consult `component-catalog.md`. Prefer `DContainer`, `DButton`, `DTextFormField`, `DEmptyState`, `DConfirmDialog`, `DSectionHeading`, `DOptionChip`, `DTaskTile`, `DCategoryTile`, and the `DSettings*` family over new code. Use the reuse → extend → create → keep-local order from `.agents/rules/ui-and-design-system.md` §6.
3. **Token check:** every color, size, radius, and text style comes from a token or the theme. Need something missing? Ask; add the token and update `design-tokens.md` only with approval. Do not use PROPOSED tokens.
4. **Light and dark:** read brightness from `Theme.of(context)` or `DHelperFunctions.isDarkMode(context)`. Check each state you add in both themes.
5. **States:** loading, empty (`DEmptyState`), and error. Readable messages only.
6. **Accessibility:** 48 dp targets, tooltips/`Semantics` on icon-only controls, contrast per the table, meaning not carried by color alone, layout survives 1.5× font scale.
7. **Boundaries:** feature widgets stay in their feature; shared widgets never import features; do not copy the existing violations (KI-09, KI-10).
8. **Performance:** `const` where possible, `ListView.builder` for lists, `RepaintBoundary` around `fl_chart`, no `IntrinsicHeight`, nothing async in `build()`.
9. **Verify** what you can and state what you could not (rendered contrast, overflow, device behavior are UNKNOWN unless you saw them; KI-40).
10. **Update references:** `component-catalog.md` if a shared widget changed, `design-tokens.md` if a token changed.

## Do not

- Migrate raw colors, remove duplicate widgets, or tidy token files unless asked (KI-31, KI-36, KI-38).
- Add fonts, `GoogleFonts.*` calls, gradients, or new accent colors.
- Edit platform files, splash/launcher config, or branding constants.

## Report format

```
UI change: <one line>
Screens/widgets touched: <files>
Shared widgets reused / extended / created: <list>
Tokens used or added (approved): <list>
Light/dark, states, accessibility checked: <list> | Not checked: <list>
Known issues touched or noticed: <IDs>
References updated: <files or "none needed">
```
