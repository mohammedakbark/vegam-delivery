# 05 · Design System

The design system lives in `lib/core/design_system/` and is exported from `design_system.dart`
(ADR-0008).
- Feature code uses **only** its tokens and components. Raw hex colours and inline magic numbers
  are forbidden by rule 3 in `CLAUDE.md`.
- Components take **primitives**, not feature models. So `StatusBadge` takes a label and a tone,
  and the feature wrapper `ShopStatusBadge` maps a `Shop` onto it. That keeps the design system
  reusable and free of dependencies.

## Visual direction

The developer supplied three reference screens from a health app ("My Wisdom"). The look
taken from them:
- a **deep forest-green gradient** header (on mobile) and sidebar (on web);
- a **soft sage canvas**, with **white cards with large radii** and soft shadows;
- **black pill primary buttons**, outline pill secondary buttons and round outline icon buttons;
- pill list rows with icon circles, and green "Active" badges;
- thin **segmented step bars**, rounded dialogs with a ✕ close, and soft-green bar charts.

The result feels calm and premium, and reads well both as a dense admin table and as a mobile app
used with one hand.

## Tokens

### Colour (`AppColors`)
| Token | Hex | Use |
|---|---|---|
| `greenDeep` → `greenMid` | `#1E4632` → `#3F7A57` | `brandGradient`: mobile header, admin sidebar, splash, launcher icon |
| `primary` | `#2F6B4A` | Links, focus rings, selected states, logo on light backgrounds |
| `primarySoft` / `primaryTint` | `#DCEBE1` / `#EEF5F0` | Chart bars, selected nav pill, tonal buttons, icon circles |
| `canvas` | `#E7ECE9` | App background (sage) |
| `surface` / `surfaceMuted` | `#FFFFFF` / `#F3F5F4` | Cards, sheets / input fills, skeletons |
| `border` / `borderStrong` | `#E2E7E4` / darker | Hairlines / input outlines |
| `ink` | `#121614` | Primary (black pill) buttons |
| `textPrimary/Secondary/Tertiary` | `#1B1F1D` / `#69736D` / `#9AA39E` | Text hierarchy |
| `success` on `successBg` | `#2F7A4F` on `#E1F0E6` | Active, in stock, approve |
| `warning` on `warningBg` | `#B7791F` on `#FBF1DC` | Pending |
| `danger` on `dangerBg` | `#E0483E` on `#FDE8E6` | Rejected, out of stock, delete |
| `info`, `neutral` | n/a | Offer badges, inactive |

All text-on-colour pairs meet WCAG AA for their sizes. Status is never shown by colour alone:
every badge has a text label and a semantics label (`Status: Pending`).

### Typography (`AppTypography`): Inter, bundled (OFL)
| Style | Size / weight | Use |
|---|---|---|
| `display` | 28 / 700 | Page titles |
| `title` | 20 / 700 | Section and sheet titles |
| `headline` | 17 / 600 | Card titles |
| `body` / `bodyStrong` | 15 / 400 · 600 | Content |
| `label` | 13 / 500 | Field labels, secondary text |
| `caption` | 12 / 500 | Meta, badges |
| `button` | 15 / 600 | Buttons |
| `metric` | 30 / 700 | Stat values |

The font is bundled rather than fetched, so the app works offline, has no layout shift and looks
the same on web and Android.

### Spacing, radii, shadows
- **Spacing** follows a 4-pt scale: `xxs 2 · xs 4 · sm 8 · md 12 · lg 16 · xl 20 · xxl 24 · xxxl 32 · huge 48`.
  There are `Gaps.v8`/`Gaps.h12`… constants for const-friendly spacing.
- **Radii:** `sm 12 · md 16 · lg 20 · xl 28 · pill`. `sheetTop` is used for mobile sheets.
- **Shadows:** a single soft elevation (`AppShadows.soft`) for raised cards and dialogs.

### Theme
`AppTheme.light()` builds Material 3 `ThemeData` from the tokens: inputs, dialogs, bottom sheets,
menus, switches, snackbars, dividers and the text theme. Stock Material widgets (`PopupMenuButton`,
`Switch`, `showDatePicker`…) therefore match without per-use styling. Dark mode is out of scope,
but all colours go through tokens, so adding it later is a theme swap.

## Component catalogue

| Group | Component | Notes |
|---|---|---|
| **buttons** | `AppButton` | Variants `primary` (ink pill) · `secondary` (outline) · `tonal` · `danger` · `ghost`. Sizes small/medium/large, optional icon, `isLoading` (spinner + taps blocked), `expand`. Disabled when `onPressed == null`. |
| | `AppIconButton` | Round icon button with a required tooltip (also its accessibility label). Variants for light surfaces and for the green header. |
| **inputs** | `AppTextField` | Label above the field, helper/error text, prefix icon/text, password visibility toggle, input formatters, autofill hints. |
| | `AppDropdownField<T>` | Typed options (`DropdownOption`) with optional icons, same look as the text field. |
| | `AppSegmentedControl<T>` | Pill segments with optional count bubbles (status filters). |
| | `AppSwitchTile` | Title, subtitle and switch in a pill row. |
| | `ImagePickerField` | Preview from bytes or URL; camera, gallery and remove callbacks; error text. Platform-neutral (bytes). |
| | `LocationCaptureField` | States idle → capturing → captured (lat/lng, accuracy, "View on map") → error with an action (open settings / turn on GPS). |
| | `FieldLabel` | Shared label style. |
| **cards** | `AppCard` | White surface with a large radius. Optional tap ripple and elevation. |
| | `StatCard` | Icon circle, metric, label. A live pulse dot when `isLive`. Tappable (drill-down to filtered lists). |
| | `InfoRow` | Icon circle, label and value, optional trailing action (like the reference "Older Adult / Sensor / Date" rows). |
| | `ListRowTile` | Pill row with icon and chevron. Has a destructive variant. |
| **feedback** | `StatusBadge` | `StatusTone` success / warning / danger / info / neutral, soft or solid. |
| | `AsyncValueView<T>` | One way to render `AsyncValue`: skeleton → data, or error with retry. Keeps previous data while refreshing. `messageFor(error)` gives user-safe text. |
| | `EmptyState` / `ErrorState` | Icon, title, message and optional action. |
| | `Skeleton` / `SkeletonList` | Shimmer placeholders without an extra package. |
| | `AppToast` | Floating success, error and info snackbars. |
| | `AppDialog`, `showConfirmDialog` | Rounded dialog with a ✕ close. Confirm dialog has a destructive style. |
| **layout** | `GreenHeaderScaffold` | Mobile: gradient header (logo, title, subtitle, actions/avatar, optional back) over a rounded white sheet. |
| | `AdminShell` | Web: green gradient sidebar with pill nav (badges), user footer and sign-out. Below 900 px it collapses to an AppBar and Drawer. |
| | `AdminPage` | Web content page: header (back, title, subtitle, actions), width-capped and padded. |
| | `Responsive` | `Breakpoints` (600 / 900 / 1200), `context.isCompact/isMediumOrWider/…`, `responsiveColumns`. |
| | `SectionHeader` | Title, optional subtitle and action link. |
| **media** | `AppNetworkImage` | Cached, with a shimmer while loading and a category-icon placeholder or error state. |
| | `AppAvatar` | Initials or image. |
| | `BrandLogo` | Custom-painted leaf "V" mark plus wordmark. The same geometry produces the launcher icon and favicon. |
| **navigation** | `AppBottomNav` | White bottom bar; the selected item turns ink and filled (shop app). |
| **charts** | `ZoneBarChart` | Soft-green rounded bars with value labels and tooltips. No chart package. |
| **steps** | `StepProgressBar` | Segmented progress bar, announced as "Step n of m". |

**Feature-level shared widgets**, which wrap the primitives above:
- `ShopStatusBadge` maps the workflow to Pending, Rejected, Active or Inactive.
- `ShopCard` and `ProductCard`.
- `RejectReasonDialog`.

## UX decisions
- **One status vocabulary in both apps:** Pending (amber), Rejected (red), Active (solid green),
  Inactive (grey). The owner's status screen and the admin list say the same thing.
- **Optimistic feedback without lying:** mutations show a loading state on the button that
  triggered them. Data refreshes from the server through realtime. Toasts confirm the result.
- **Forms validate per step or field** with the same rules as the database, so users rarely see a
  server error.
- **Destructive actions** (delete product, deactivate shop, sign out) always ask for confirmation.
  Reject asks for an optional reason, which the owner then sees.
- **Responsive admin:** a table on wide screens and cards on narrow ones. The sidebar becomes a
  drawer below 900 px. Pages cap their width at 1280 px.
- **Mobile ergonomics:** primary actions sit in the bottom area, the bottom navigation is a pill,
  large tap targets (≥ 44 px), and keyboard actions (next/done) are wired through each form.
- **Accessibility:** tooltips on icon buttons, semantics labels on badges and steps, never colour
  alone, and contrast-checked colour pairs.
- **Brand continuity:** the native launch screen (Android) and the HTML boot loader (web) use the
  same gradient and mark as the Flutter splash, so there is no white flash.

## Testing
`test/core/design_system/components_test.dart` covers:
- `AppButton`: tap, loading state blocking taps, disabled semantics.
- `StatusBadge` semantics.
- `AppTextField`: validation and the password toggle.
- `StepProgressBar` semantics.
- `AppSegmentedControl` selection.
- `ZoneBarChart` labels.
- `AsyncValueView`: error and data states.
