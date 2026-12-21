---
name: "Vevahar Book Design System"
description: "High-contrast Telegram-inspired dark Android mobile design system for Gujarati family shagun & chandlo tracking."
---

## Overview

Vevahar Book is a digital companion to the traditional Gujarati family vyavahar (shagun & chandlo) notebook. Built for non-technical family members aged 30 to 65 on Android phones, the visual language pairs **Telegram Dark Mode** clarity with generous 56dp+ tap targets and unmistakable hierarchy.

The design style uses a **Deep Near-Black Canvas** (`#0E0E0E`) with **Grouped Dark Cards** (`#1B1B1D`), **Pill Search & Segmented Controls** (`#232325` / `#323236`), **Slate-Blue Pill CTAs** (`#4E7391`), colorful circular icon badges, and **Dark Frosted Floating Navigation & Action Pills** (`rgba(30, 30, 32, 0.85)` with `backdrop-filter: blur(24px)`). Every interactive element is high-contrast (WCAG AA 4.5:1+) and never relies on color alone to convey meaning.

## Colors

The palette is anchored in **Deep Near-Black** (`#0E0E0E`) for the canvas and **Charcoal Slate** (`#1B1B1D`) for grouped cards, paired with **Telegram Slate Blue** (`#4E7391`) for primary pill buttons and FABs. Crisp white (`#FFFFFF`) and muted silver-grey (`#9E9EA4`) ensure effortless reading.

- **Primary (`#4E7391`):** Primary pill buttons, FABs, and active toggles with crisp white text (`#FFFFFF`).
- **Secondary (`#7D98B0`):** Soft slate-blue highlights, active icon accents, and secondary container pills (`#323236`).
- **Semantic Status:** Positive green (`#2E9E63` / `#7EE2A8` on `#163323`) for received entries and warning amber (`#E0961F` / `#FFD082` on `#36260E`) for given/return reminders, always paired with a clear icon and text label.

```yaml
colors:
  primary: "#4E7391"
  on-primary: "#FFFFFF"
  primary-container: "#21303D"
  on-primary-container: "#C8DFF2"
  secondary: "#7D98B0"
  on-secondary: "#0E0E0E"
  secondary-container: "#323236"
  on-secondary-container: "#FFFFFF"
  surface: "#0E0E0E"
  on-surface: "#FFFFFF"
  surface-container-low: "#161618"
  surface-container: "#1B1B1D"
  surface-container-high: "#232325"
  on-surface-variant: "#9E9EA4"
  outline: "#2A2A2D"
  outline-variant: "#38383C"
  positive: "#2E9E63"
  on-positive: "#081C11"
  positive-container: "#163323"
  on-positive-container: "#7EE2A8"
  warning: "#E0961F"
  on-warning: "#1A1100"
  warning-container: "#36260E"
  on-warning-container: "#FFD082"
  error: "#F26B6B"
  on-error: "#1F0606"
```

## Typography

Clean, humanist sans-serif typography using **Noto Sans** (paired with **Noto Sans Gujarati** and **Noto Sans Devanagari** in screen stylesheets so Gujarati, Hindi, and English scripts render with uniform weight and clear open counters). Body text is minimum `16px` (`16sp`), page titles are `32px` bold, and currency amounts are oversized with `tabular-nums` for instant scanning.

```yaml
typography:
  display-lg:
    fontFamily: "Noto Sans"
    fontSize: 40px
    fontWeight: 700
    lineHeight: 46px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Noto Sans"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 38px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Noto Sans"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 38px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Noto Sans"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Noto Sans"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "Noto Sans"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Noto Sans"
    fontSize: 18px
    fontWeight: 400
    lineHeight: 26px
    letterSpacing: 0px
  body-md:
    fontFamily: "Noto Sans"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Noto Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Noto Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.1px
```

## Layout & Spacing

Single-column native Android mobile layout (`360px` base frame) with generous `16px` horizontal page margins and `12px` to `16px` vertical rhythm between cards. All interactive controls maintain a minimum `56px` (`56dp`) touch target height for effortless one-handed thumb operation.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 32px
  page-margin: 16px
```

## Elevation & Depth

Surfaces follow a clean dark-mode hierarchy:

- **Solid Dark Content Layer:** Grouped cards (`#1B1B1D`) and inputs/pill search bars (`#232325`) sit directly on the `#0E0E0E` canvas with subtle `1px` `#2A2A2D` dividers between rows.
- **Dark Frosted Floating Chrome:** Translucent charcoal (`rgba(30, 30, 32, 0.84)` with `backdrop-filter: blur(24px)`, a `1px` subtle light border `rgba(255, 255, 255, 0.08)`, and soft shadow) is used on the top circular action pills, scrolled compact header, floating bottom navigation pill, and bottom action bar.

## Shapes

Generous, friendly corner radii soften the interface and echo rounded Android Material surfaces:

- **Cards:** `20px` (`rounded-xl`)
- **Buttons & Inputs:** `16px` (`rounded-lg`)
- **Floating Glass Bars & Navigation Pill:** `28px` (`rounded-bar`)
- **Chips & Pills:** `9999px` (`rounded-full`)

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 16px
  lg: 16px
  xl: 20px
  bar: 28px
  full: 9999px
```

## Motion & Micro-interaction

Fast, reassuring feedback that never distracts or slows down low-end Android devices. Tap states respond immediately; sheet and tab transitions settle smoothly without bounce.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

Warm, respectful, and plain-spoken—written like a helpful family member, never technical or corporate.

- **Terminology:** Use everyday family words: "Function at my home" / "I attended a function" instead of "Host" / "Guest"; "You should return ₹1,000" instead of "Net payable balance".
- **Multilingual Readiness:** Labels and cards must accommodate longer Gujarati (`રમેશભાઈ પટેલ`), Hindi, and English strings gracefully without clipping or truncation.
- **Numbers & Currency:** Use Indian digit grouping (`₹4,56,000`, `₹2,101`) and traditional shagun amounts ending in `1` (`₹101`, `₹501`, `₹1,101`, `₹2,101`, `₹5,001`, `₹11,001`).
- **Action Labels:** Clear verb-first labels (`Create function`, `Add entry`, `Save and add next`, `Use ₹2,100`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
