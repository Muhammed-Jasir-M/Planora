---
name: editorial-frontend-design
description: >-
  Enforces Planora's (Dedo) Hybrid Modern Editorial design system for Flutter UI to ensure
  the task management and productivity app feels crisp, tactile, and handcrafted rather than a generic template.
---

# Editorial Frontend Design Skill — Planora (Dedo)

This skill enforces strict UI/UX and visual design guidelines for all Flutter widgets, screens, and components in **Planora** (`Dedo-Todo-App`).

## Anti-AI UI Rules (What to NEVER do)
- ❌ **No neon gradients or clashing glows:** Avoid vibrant magenta/purple halos or arbitrary multi-stop neon borders. Keep Planora's primary accent focused on key primary CTAs (`DButton`, active nav, calendar date highlights).
- ❌ **No borderless white-on-white or dark-on-dark surfaces:** Never place a light or dark container directly on a matching background without a `1.0dp` hairline border or distinct `SurfaceSubtle` contrast.
- ❌ **No bubble-wrap UI:** Avoid wrapping every small label or stat in bloated `24dp` circular pill containers.
- ❌ **No glassmorphism abuse:** No arbitrary `BackdropFilter` blur overlays over lists or forms.
- ❌ **No raw hardcoded hex colors:** Always import `DColors` and `DSizes`.

## Editorial Design Principles (What to ALWAYS do)
- ✅ **Tactile Editorial Surfaces:** Warm archival paper (`#FBFBFA` light, `#131312` dark) with elevated cards (`#FFFFFF` light, `#1C1C1A` dark) and crisp `1.0dp` hairline borders (`#C5C2BC` light, `#383834` dark).
- ✅ **Restrained Radii:** Crisp corners (`4dp`–`8dp` for chips/tiles, `10dp` for cards/inputs, `12dp` for primary buttons).
- ✅ **Typographic Hierarchy:**
  - Crisp title and headline weights with Google Fonts (`Poppins` for headings/titles, `Lato` for body/labels).
  - Clear priority chips and task status indicators.
- ✅ **Semantic & Balanced Accent Palette:**
  - **Primary (`#8C97EF` / `#6366F1`):** Planora signature accent for primary actions and active navigation.
  - **Secondary / Warm Amber (`#D97706`):** Complement for medium priority, warnings, and pending tasks.
  - **Forest Sage (`#264E36`):** Completed tasks, streaks, productivity milestones, and backup/restore.
  - **Terracotta (`#B3542B`):** Urgent / high-priority deadlines, overdue alerts, and destructive actions.
- ✅ **Information Density with Breathing Room:** Compact, well-aligned task lists (`16dp` section gaps, clear padding inside cards) with zero overlapping chart labels.
