# DESIGN.md: Finance Tracker Template

## 1. Overview

A dark, card-based personal finance app. It uses a near-black canvas, soft elevated cards, one blue primary accent, and a single sans-serif family. Layouts are mobile-first, with generous padding, large rounded corners, and bold numeric figures that carry the visual hierarchy.

**Principles**
- **Numbers first:** Balances and amounts are the largest type on each screen.
- **Quiet surfaces:** Cards sit slightly above the background and are separated by thin borders rather than heavy shadows.
- **One accent:** Blue marks the primary action and active state. Color elsewhere is reserved for categories and status.
- **Consistent rhythm:** Same gutters, corner radii, and card patterns on every screen.

## 2. Color

### Core tokens
| Role | Token | Value | Usage |
|---|---|---|---|
| Background | `background` | #09090b | Screen canvas |
| Foreground | `foreground` | #fafafa | Primary text, icons |
| Card | `card` | #111114 | Cards, bottom nav, icon buttons |
| Card text | `card-foreground` | oklch(0.95 0.01 240) | Text on cards |
| Primary | `primary` | #3b82f6 | Primary buttons, active tabs, hero balance card, links |
| Primary text | `primary-foreground` | #ffffff | Text on primary |
| Secondary | `secondary` | oklch(0.25 0.015 240) | Secondary surfaces |
| Muted | `muted` | #18181b | Progress tracks, disabled states |
| Muted text | `muted-foreground` | #a1a1aa | Labels, captions, helper text |
| Border | `border` | #18181b | Card outlines, dividers |
| Input | `input` | oklch(0.25 0.015 240) | Input backgrounds |
| Destructive | `destructive` | oklch(0.68 0.22 25) | Errors, over-budget states |
| Ring | `ring` | #3B82F6 | Focus rings |

### Chart palette
| Token | Value | Typical use |
|---|---|---|
| chart-1 | #3b82f6 (blue) | Bills |
| chart-2 | #f59e0b (amber) | Transport |
| chart-3 | #ec4899 (pink) | Shopping |
| chart-4 | #10b981 (emerald) | Food |
| chart-5 | #8b5cf6 (violet) | Spare / additional category |

### Semantic status colors
- **Expense / over budget:** rose-500, used for negative amounts and warnings.
- **Income / under budget / success:** emerald-500, used for positive amounts and confirmations.
- **Warning:** amber-500 for nearly-full budgets.

### Category tints
Each category gets a tinted tile: its color at 10% opacity as the background, with the full-strength icon on top. Current mappings are orange (food), blue (transit), emerald (income), pink (shopping), and amber (dining).

## 3. Typography

- **Font family:** Instrument Sans for both headings and body. There is no secondary display face.
- **Weights:** Bold (700) for headings, amounts, and buttons. Semibold (600) for chips and labels. Medium (500) for captions.

| Level | Size | Weight | Notes |
|---|---|---|---|
| Hero figure | 36px (text-4xl) | Bold | Total balance, total budget |
| Screen title | 24px (text-2xl) | Bold, tight tracking | Page titles, e.g. "Dashboard", "Budget" |
| Modal/sub title | 20px (text-xl) | Bold | Header on secondary screens, section titles |
| Section title | 18px (text-lg) | Bold | Card titles, "By Category" |
| Amount (list) | 14px | Bold | Transaction amounts |
| Body | 14px (text-sm) | Medium/Bold | Item names, button labels |
| Caption | 12px (text-xs) | Medium | Subtitles, status text |
| Micro label | 10–11px | Bold, uppercase, wide tracking | Eyebrow labels, nav labels, category names |

Eyebrow labels (uppercase, widest tracking, muted) introduce numbers such as "Total Balance", "Spent", and "Left".

## 4. Layout and Spacing

- **Screen gutter:** 20px (px-5) on all sides.
- **Top padding:** 32px (pt-8) for the header row.
- **Section spacing:** 32px (mb-8) between major blocks.
- **List spacing:** 16px (space-y-4) between items.
- **Inner card padding:** 20px for list cards, 24–28px for feature cards, 32px for input hero cards.
- **Bottom clearance:** 128px (pb-32) on scrollable content so the nav never covers the last item.
- **Grids:** Two-column stats, four-column category pickers with 16px gaps.

## 5. Shape and Elevation

- **Corner radius base:** 0.75rem.
- **Scale in use:**
  - Icon tiles and small buttons: 12px (rounded-xl)
  - List cards, primary buttons, toggles, chips: 16px (rounded-2xl)
  - Feature and hero cards: 24px (rounded-3xl)
  - Nav and round badges: full circle
- **Borders:** 1px `border` token on every card. This is the main way cards separate from the background.
- **Shadows:**
  - Cards: subtle shadow (shadow-sm).
  - Primary CTAs and the hero balance card: a shadow tinted with the primary color (shadow-lg shadow-primary/20). This gives the accent a soft glow.
  - Floating action button: stronger primary-tinted shadow.
- **Hero card decoration:** A blurred light orb in the bottom-right corner of the primary card adds depth.

## 6. Iconography

- **Library:** Phosphor icons via Iconify. Use the **duotone** style for category and feature icons, and the **bold** or **fill** style for interactive and active states.
- **Sizes:** 20px for inline meta icons, 24px for nav and buttons, 28–32px inside category tiles.
- **Active nav icon:** Filled variant in primary color. Inactive icons are duotone in muted color.

## 7. Components

### Header
- Left-aligned title with an eyebrow subtitle (e.g. month) on main screens.
- Right side holds a 48px square icon button: card background, border, small shadow, scale-down press effect.
- Secondary screens use a centered title with a back button on the left and a matching spacer on the right, separated by a bottom border.

### Hero balance card
- Full-width primary-colored card, 24px radius, 28px padding.
- Eyebrow label, large bold balance, then a two-column split for income and expenses separated by a thin vertical divider.

### Segmented control / period chips
- Pill-style buttons with 16px radius. The active one is solid primary with a glow; inactive ones are card-colored with a border and muted text.
- Also used as the two-way Expense / Income toggle inside a bordered container.

### Chart cards
- Card container with a title row and a text-link action on the right ("Details ›").
- Donut charts use a 24px stroke, 90° rotation, and the chart palette. A centered label shows the total with a small uppercase caption.
- A two-column legend uses 10px colored dots with muted labels.

### Transaction row
- Card with 16px radius, 16px padding, horizontal layout.
- Left: 48px tinted category tile.
- Middle: bold name and a muted meta line ("Today • 14:20").
- Right: bold amount, rose for expenses and emerald for income.

### Budget category card
- Card with icon tile, name, "spent of limit" caption, and percentage on the right.
- A 10px rounded progress bar on a muted track. Fill color changes with status: category color normally, amber when near the limit, rose when exceeded.
- Footer line shows remaining amount or an alert. Alerts appear in a tinted box with a warning icon.

### Category picker
- Four-column grid of 56px rounded tiles.
- Selected: solid primary tile with a glow and a primary ring offset.
- Unselected: card tile with border and muted icon. Pressing scales it down slightly.
- Small uppercase label below each tile.

### Input fields
- Full-width card rows with a leading muted icon, borderless transparent text input, and 16px padding.
- The amount input is a large centered numeric field with a primary-colored currency symbol.

### Buttons
| Type | Style |
|---|---|
| Primary | Solid primary, white bold text, 16px radius, primary-tinted shadow, scale-down on press |
| Secondary chip | Card background, border, muted text |
| Inverse (on dark screens) | White background, black text, subtle white glow |
| Text link | Primary color, bold, small |
| Icon button | 48px square card with border, scale on press |
| Floating action | 56px square, primary, offset above nav, scale on press |

### Bottom navigation
- Fixed to the bottom with a blurred, semi-transparent card background and a top border.
- Four items, evenly spaced: Home, Stats, Budget, Profile.
- Each item: icon above a 10px uppercase bold label.
- Active item uses the primary color; inactive items use muted foreground.

### Warning / alert strip
- Small inset box with a tinted background (5% opacity of the status color), rounded-lg corners, 11px bold text, and a leading icon.

## 8. Interaction and Motion

- **Press feedback:** Buttons and tiles scale to 95% (or 90% for the floating button) on press. Transitions are quick and unobtrusive.
- **Hover/active color:** Nav icons shift to primary on tap.
- **No heavy animation:** The system relies on state changes and press feedback, not decorative motion.

## 9. Patterns and Rules

1. Every card uses the same border, radius family, and padding scale.
2. Primary color is reserved for the main action, active state, and the hero balance. Don't use it for decoration.
3. Amounts are colored by direction: rose for money out, emerald for money in.
4. Category color appears only inside its tile and its progress bar, never as a page accent.
5. Headings use the heading font class on every h1 and h2.
6. Scrollable content always has bottom clearance for the nav.
7. Uppercase tracked micro-labels are used for eyebrows, category names, and nav labels only.
8. Full-width primary buttons close each form or detail screen, placed in a footer with a top border.

## 10. Screen Templates in This Project

| Screen | Pattern |
|---|---|
| Home (Dashboard) | Header with bell button, hero balance card, period chips, donut chart card, recent transactions list, floating add button, bottom nav |
| Budget | Header with filter button, total budget card with ring progress, category progress cards with alerts, full-width "Update Budget" button, bottom nav |
| Add Transaction | Back-button header, Expense/Income toggle, hero amount input, category tile grid, description and date fields, footer save button |

**Note on consistency:** A few elements use fixed status and white values (for example, white headings and rose/emerald amounts). These match the current design, but if the theme changes, they will not follow it automatically. Replacing them with the foreground token would keep everything themeable.
