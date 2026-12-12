---
name: "MOON ONLINE — Cinematic Discovery System"
description: "Dark midnight-navy mobile design system for MOON ONLINE, built for Flutter feasibility with cobalt-to-cyan brand accents and crisp geometric typography."
---

## Overview

**MOON ONLINE** is a cinematic, modern, and clean mobile movie-discovery experience designed for practical Flutter implementation. The visual identity is anchored directly in the official MOON ONLINE brand mark: a deep Midnight Navy canvas (`#212131`) paired with pure white typography and a selective Deep Cobalt Blue (`#0B4BC7`) to Electric Cyan (`#02B4D3`) accent gradient.

Rather than competing with film artwork using heavy neon glows, gold accents, or glassmorphic blur, 75–85% of the interface stays restrained in dark navy and slate surfaces so movie posters and backdrops provide the primary photographic color. Every layout maps cleanly to standard Flutter widgets (`Scaffold`, `AppBar`, `ListView`, `GridView`, `TextFormField`, `BottomNavigationBar`, `Hero`, `SnackBar`, and `AlertDialog`).

## Colors

The palette inherits its exact core values from the official MOON ONLINE logo and expands into restrained supporting surfaces and accessible text roles.

- **Midnight Navy (`#212131`)**: Primary application background matching the logo's dark backdrop.
- **Primary Surface (`#292B3D`) & Secondary Surface (`#303247`)**: Tonal elevation tiers for movie cards, bottom navigation, search fields, and metadata chips.
- **Deep Cobalt Blue (`#0B4BC7`) & Electric Cyan (`#02B4D3`)**: Brand primary and accent colors used for primary CTAs, active navigation states, and key interactive highlights (including the official Cobalt-to-Cyan linear gradient).
- **Pure White (`#FFFFFF`), Secondary Text (`#A9ADBF`), & Muted Text (`#777E96`)**: High-contrast typographic hierarchy.
- **Semantic States**: Error (`#E85D68`) for validation and API retry states; Success (`#35B88B`) for watchlist confirmation feedback.

```yaml
colors:
  midnight-navy: "#212131"
  pure-white: "#FFFFFF"
  deep-cobalt: "#0B4BC7"
  electric-cyan: "#02B4D3"
  primary-surface: "#292B3D"
  secondary-surface: "#303247"
  secondary-text: "#A9ADBF"
  muted-text: "#777E96"
  subtle-border: "#414358"
  primary: "#0B4BC7"
  on-primary: "#FFFFFF"
  secondary: "#02B4D3"
  on-secondary: "#121826"
  surface: "#212131"
  on-surface: "#FFFFFF"
  surface-container: "#292B3D"
  on-surface-container: "#FFFFFF"
  surface-container-high: "#303247"
  on-surface-container-high: "#FFFFFF"
  on-surface-variant: "#A9ADBF"
  outline: "#414358"
  outline-variant: "#777E96"
  error: "#E85D68"
  on-error: "#1A1014"
  success: "#35B88B"
  on-success: "#0F1C18"
```

## Typography

**Manrope** drives screen headings, movie titles, and section headers with geometric confidence matching the MOON ONLINE wordmark. **Inter** handles body copy, overviews, form inputs, and metadata labels for crisp legibility on mobile viewports. **JetBrains Mono** is reserved for tabular runtime, release year, and rating figures where needed.

```yaml
typography:
  display-lg:
    fontFamily: "Manrope"
    fontSize: 36px
    fontWeight: 800
    lineHeight: 42px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Manrope"
    fontSize: 28px
    fontWeight: 800
    lineHeight: 34px
    letterSpacing: -0.4px
  headline-lg:
    fontFamily: "Manrope"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: -0.3px
  headline-md:
    fontFamily: "Manrope"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 26px
    letterSpacing: -0.2px
  title-lg:
    fontFamily: "Manrope"
    fontSize: 18px
    fontWeight: 700
    lineHeight: 24px
    letterSpacing: -0.1px
  title-md:
    fontFamily: "Manrope"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Inter"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Inter"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.3px
  mono-sm:
    fontFamily: "JetBrains Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile-first single-column architecture (`390px` reference frame) built on a strict `4px` base grid (`16px` horizontal page padding, `12px`–`16px` card gutters, `24px` section spacing). Horizontal carousels (`ListView.builder` with `Axis.horizontal`) and 2-column movie grids (`GridView.builder`) maintain predictable, overflow-free Android smartphone ergonomics.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 28px
  page-margin: 16px
```

## Elevation & Depth

Depth is achieved through **tonal surface layering** (`#212131` → `#292B3D` → `#303247`) paired with subtle `1px` borders (`#414358`) and restrained dark ambient shadows. Glassmorphism, heavy backdrop blurs, and glowing neon shadows are intentionally avoided to preserve Flutter performance and clean visual hierarchy.

## Shapes

Controlled, modern rounded corners unify cards, posters, buttons, and inputs without feeling overly bubbly.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 14px
  lg: 16px
  xl: 20px
  full: 9999px
```

## Motion & Micro-interaction

Motion mirrors Flutter's implicit animation widgets (`AnimatedContainer`, `AnimatedOpacity`, `AnimatedSwitcher`, and `Hero` shared-element transitions). Interactions feel crisp and responsive without decorative loops.

```yaml
motion:
  state-change:
    duration: 180ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-enter:
    duration: 280ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  hero-transition:
    duration: 320ms
    delay: 0ms
    timingFunction: cubic-bezier(0.4, 0, 0.2, 1)
```

## Voice & Content Strategy

- **Tone**: Concise, cinematic, and helpful. No marketing fluff or filler copy.
- **Capitalisation**: Title Case for screen titles and primary CTA buttons (`Get Started`, `View Details`, `Add to Watchlist`, `Explore Movies`); Sentence case for descriptions, empty states, and helper text.
- **Formatting**: Ratings display as `8.4` with a crisp star icon and `tabular-nums`; runtimes as `2h 18m`; release years as 4-digit integers (`2025`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Searchbar** → `@components/searchbar.html` — `searchbar-standard`, `searchbar-with-suggestions`

## Do's and Don'ts

- **Do** use the exact full horizontal MOON ONLINE logo on the Welcome screen and the cropped square emblem on Home, Search, and Watchlist headers.
- **Do** use the Cobalt-to-Cyan gradient (`#0B4BC7` → `#02B4D3`) selectively on primary CTAs, active nav highlights, and key accents.
- **Do** keep 75–85% of the UI in Midnight Navy (`#212131`) and dark supporting surfaces (`#292B3D`, `#303247`).
- **Don't** use gold, amber, orange, purple, or neon cyberpunk colors as primary UI colors.
- **Don't** use `backdrop-blur` or heavy glassmorphism.
- **Don't** introduce authentication, profile, payment, or video-streaming player UI.
