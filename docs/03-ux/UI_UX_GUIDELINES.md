# UI/UX GUIDELINES — Design System

> Active delivery: ADR-024/DELIVERY_SCOPE applies approved reductions. ADR-025 limits all mobile build/run/testing/signing/distribution to Android until after actual Android production release; iOS-specific columns/design below are preserved future reference for T-185, never current gate requirements.

| Field | Value |
|---|---|
| Status | Draft v0.1 |
| Owner | UX/UI Designer |
| Last updated | 2026-12-03 |
| Related | [DESIGN](../05-ai-development/DESIGN.md) (implementation guidance), [SCREEN_SPECIFICATIONS](SCREEN_SPECIFICATIONS.md) |

## 1. Purpose
Source of truth for design tokens, components, accessibility and platform conventions. Derived from DOC §6 and `Wireframe.png`. Final brand assets (logo, illustrations) are **TBD**.

## 2. Principles

Icon-label follow-up (2026-12-13, T-186): size shortcut/category grids using
rendered labels and the user's text scale, rather than a fixed narrow column
count. Category compounds may wrap at word boundaries; single-column layouts
use horizontal icon/text tiles. Navigation reserves an equal icon slot for
raised and ordinary icons, uses readable one-line labels and balanced reflow
when all destinations cannot fit. Keep original full destination names in
tooltips/accessibility when displaying short labels (Catalog/Clients). Do not
clip words, add ellipsis to these labels or clamp user font scaling.

Compact layout follow-up (2026-12-13, T-186): record-oriented pages may opt into
8dp item gaps; forms keep their default spacing. Repeated cards use 12dp padding
and 6dp internal gaps where appropriate. Group related actions with
`SbActionGroup` and information/actions with `SbAdaptiveRow`/`SbCompactCard`:
wrap naturally at ordinary widths, stack below 280/300dp content width or above
150% text, retain all labels and at least 48dp interactive targets. Never truncate
amounts, reduce text scaling or remove field/error/consent content to save space.
Financial summary spacing takes precedence where accessibility checks require
it. Already compact product rows, settings menus, forms and Admin tables are not
redesigned. Full dispositions: [compact audit](../../COMPACT_UI_AUDIT.md).

2026-12-13 user-approved reference-inspired follow-up (T-186): the attached
SupplyMate example informs icon-led categories, restrained pastel cards,
role-specific welcome panels, clearer search/actions and state illustrations.
Supply Biz keeps its existing coral/cream branding, Manrope, navigation and
functional data. Use local outlined vector glyphs, consistent 64dp action tiles,
wrapping labels and text-plus-icon status communication. Decorative welcome art
may collapse at large text; never reduce font scaling or hide functional content.
The reference's Money/bills/promotions do not imply new features. Implementation
and acceptance: [reference enhancement review](../07-testing/T186_REFERENCE_ENHANCEMENT.md).
1. **Clarity over density** — one primary action per screen, large numerals for money and quantities.
2. **Readable English layouts** — layouts tolerate 30–40% longer strings; never truncate amounts.
3. **Status at a glance** — consistent colour + icon + text for every status (never colour alone).
4. **Forgiving** — confirm destructive actions; undo where possible (e.g., removing cart item).
5. **Fast on low-end devices** — flat layouts, cached images, minimal animation.

## 3. Design Tokens

### 3.1 Colour
| Token | Hex | Usage | Contrast note |
|---|---|---|---|
| `primary` | #E86848 | Decorative coral from the HTML mockups | Use strong coral for text and controls |
| `primaryStrong` | #B4492E | Accessible coral: text/links, filled buttons and app bars with white labels | ≥ 4.5:1 on white and cream |
| `primaryContainer` | #F8E8E0 | Coral selection/background tints | — |
| `accent` (CTA) | #B4492E | Primary CTAs ("Order Now", "Add to Cart", "Continue") | White text ≥ 4.5:1 |
| `accentContainer` | #F8E8E0 | Add buttons and CTA tints; success retains its semantic green | — |
| `success` / `successContainer` | #067647 / #DCFAE6 | Delivered, Active, Verified, Paid | ✓ |
| `warning` / `warningContainer` | #B54708 / #FEF0C7 | Pending, New, Low stock | ✓ |
| `error` / `errorContainer` | #B42318 / #FEE4E2 | Cancelled, Rejected, Failed, Inactive, Payable | ✓ |
| `info` / `infoContainer` | #175CD3 / #D1E9FF | Out for delivery, Scheduled | ✓ |
| `surface` | #FFFFFF | Cards | — |
| `background` | #F8F0E8 | Warm cream screen background | — |
| `onSurface` | #263746 | Navy primary text and admin header | ≥ 4.5:1 on light surfaces |
| `onSurfaceVariant` | #56636E | Muted text; darkened from mockup grey for contrast on beige/cream | ≥ 4.5:1 on light surfaces |
| `outline` | #DDD3C6 | Decorative dividers/card borders; input boundaries use onSurfaceVariant | — |
| Metric tile pastels | #F8E0C8, #D8F0D8, #F8E8E0, #F0E8D8 | Dashboard tiles (text uses `onSurface`); neutralContainer is #F0E8D8 | — |

T-186 uses the existing [vendor](../mockups/vendor-app.html), [customer](../mockups/customer-app.html) and [admin](../mockups/admin-panel.html) screen composition as the visual reference. Mobile headers use decorated coral gradients (#DF6141 → #E36545 → #D8573A), rounded 30dp lower corners and bold 21sp white titles. Primary Sb buttons use a coral gradient with 19sp bold labels; small links retain strong coral for contrast. Admin uses a persistent navy sidebar, white toolbar, split coral authentication layout and pastel metric/table surfaces. Existing business routes, actions, state handling and approved scope remain authoritative. Dark mode stays outside v1.

### 3.2 Status badge mapping
| Status | Colour | Icon |
|---|---|---|
| NEW, PENDING, PENDING_APPROVAL, Low stock | warning | clock |
| ACCEPTED (Confirmed), PREPARING (Packed) | info | check-circle / package |
| OUT_FOR_DELIVERY, Scheduled | info | truck |
| DELIVERED, ACTIVE, VERIFIED, PAID, Settled | success | check |
| CANCELLED, REJECTED, FAILED, INACTIVE, Payable | error | x-circle |
| PAUSED | onSurfaceVariant on #F0E8D8 | pause |

### 3.3 Typography
Font: **Manrope** from the Google Fonts source, bundled locally in weights 400-800. The latest user reference (2026-12-03) supersedes the intermediate Noto Sans trial. Headings use 700-800, body text 400-500, and labels/badges 600-700. Browser stack: Manrope, Inter, system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; mobile uses equivalent native fallbacks. Retain the system-only stack on the earliest Phase 1 inventory reference. Respect OS text scaling up to 200%.

| Style | Size/Line (sp) | Weight | Usage |
|---|---|---|---|
| displaySmall | 28/36 | 800 | Hero headlines |
| headlineSmall | 22/30 | 800 | Screen titles (large) |
| titleMedium | 15/22 | 700 | Card/section titles (app-bar override: 21sp/800) |
| bodyLarge | 16/24 | 400 | Primary body |
| bodyMedium | 14/20 | 500 | Secondary body |
| labelLarge | 15/20 | 700 | Buttons; gradient primary buttons use 19sp/700 |
| labelSmall | 12/16 | 600 | Captions (timeline labels use 14sp/700) |
| amountLarge | 24/32 | 800, tabular figures | Totals, metric values |

Implementation note (T-009): status badges, bottom navigation labels, and field
helper/error/counter text use 14 sp / 20 sp at weight 600 for legibility.
The 12 sp token remains available for captions. All Material text styles,
including field helper/error styles, inherit the bundled locale font and fallback.

### 3.4 Spacing, shape, elevation
- 4-pt grid: 4, 8, 12, 16, 20, 24, 32. Screen padding 16; card padding 12–16; list gap 12.
- Radius: cards 18, buttons 16, inputs 14, chips 20 (pill), bottom sheets 24 (top). Mobile bottom navigation uses a rounded 26dp white surface with outer spacing and a tinted selected icon.
- Elevation: cards 1 dp with subtle shadow/outline; bottom nav 3 dp; sheets 4 dp.
- Iconography: rounded line icons (Material Symbols Rounded), filled when selected; colour-coded by function.

## 4. Components (Flutter package `ui_kit`, prefix `Sb`)
| Component | Variants / notes |
|---|---|
| `SbButton` | primary (accent), secondary (outline primaryStrong), tertiary (text), destructive; sizes L (52 h, full-width CTA), M (44), S (36 — only non-primary, still 48 hit area); loading state |
| `SbIconButton` | min 48×48 hit area |
| `SbTextField` | label, helper, error, prefix (₹, +91), counter; numeric/amount variants |
| `SbOtpField` | Six numeric boxes sharing the Login layout; advance/backspace, complete-code paste and existing autofill/verification retained. Use two aligned rows of three when six 48dp boxes cannot fit; never shrink targets or clamp text scaling |
| `SbQuantityStepper` | −/value/+ ; min/max; long-press repeat; announces value |
| `SbChip` / `SbFilterChips` | filter tabs (All/New/…) with counts |
| `SbStatusBadge` | maps status enum → colour/icon/label (§3.2) |
| `SbMetricTile` | label, value (amountLarge), optional delta, tint |
| `SbCard`, `SbListTile` | product, vendor, order, customer, ledger entry variants |
| `SbProductRow` | image, name, unit, price, stepper/Add |
| `SbAmountText` | RULE-01 formatting, tabular figures, semantics "rupees" |
| `SbDateSelector`, `SbMonthSelector`, `SbTimeSlotPicker`, `SbWeekdayPicker` | |
| `SbBottomSheet`, `SbDialog` (confirm/destructive) | |
| `SbSearchBar` | debounce 300 ms |
| `SbEmpty`, `SbError`, `SbSkeleton`, `SbOfflineBanner`, `SbLockedFeature`, `SbSyncChip` | global states |
| `SbStepper` | order timeline & onboarding steps |
| `SbUploadField` | type/size validation, preview, progress, retry |
| `SbBottomNav` | 5 items max, labels always visible |
| `SbChart` (bar, pie) | wraps `fl_chart`; includes accessible data table alternative |

## 5. Accessibility (NFR-010)
- Contrast ≥ 4.5:1 text, ≥ 3:1 large text/icons/UI boundaries.
- Touch targets ≥ 48×48 dp (Android) / 44×44 pt (iOS).
- Every interactive element has a semantic label in English; images decorative unless informative.
- Amounts read as "eight hundred rupees"; statuses read with text, not colour.
- Charts provide a "View as table" alternative.
- Focus order follows visual order; errors announced via live region.
- Support OS text scaling to 200%: layouts wrap; no fixed-height text containers.
- Reduce-motion respected (disable non-essential animations).
- Test with TalkBack now; VoiceOver only after Android production release (ADR-025) ([TEST_STRATEGY §6](../07-testing/TEST_STRATEGY.md)).

## 6. Responsive Layout
| Width (dp) | Behaviour |
|---|---|
| < 360 | Compact: 2-column grids become 2 narrow columns; metric tiles stack; stepper compact |
| 360–480 | Baseline design (mockups) |
| > 480 (large phones/tablets) | Content max-width 560 centred; grids up to 4 columns |
Portrait-only on phones. Safe areas respected (notches, gesture bars). Keyboard never covers focused field or primary CTA (scroll into view).

## 7. Platform Guidelines
| Topic | Android | iOS |
|---|---|---|
| Back navigation | System back / predictive back (Android 14+); confirm before discarding forms | Swipe-back gesture; same discard confirmation |
| Date/time pickers | Material pickers | Cupertino-style via adaptive widgets |
| Dialogs | Material `AlertDialog` | `CupertinoAlertDialog` (adaptive) |
| Haptics | Light on stepper/confirm | Same (UIImpactFeedback light) |
| Share | Android sharesheet | UIActivityViewController |
| Permissions copy | Runtime rationale before system dialog | Info.plist purpose strings (English) |
| Fonts | Bundled Noto | Bundled Noto (consistent rendering) |

## 8. Content & Microcopy
- Tone: friendly, simple, respectful. Avoid jargon; "Khata" kept as-is in English.
- Numbers: Indian grouping; dates `12 Sep 2025` (EN) / `12 सित॰ 2025` (HI); time `7:00 AM`.
- Error messages state what happened + what to do ("No internet. Your delivery update is saved and will sync automatically.").

## 9. Open Items
Logo/illustrations, dark mode, final CTA wording "Place Order".

## 10. Compact mobile forms (T-186, 2026-12-13)

Use `SbFieldLabel` above text fields and dropdowns instead of outline floating
labels. Reuse original localized labels and original field behavior. The shared
theme provides a 48dp minimum, 12dp inset/radius and aligned 48dp icon slots;
allow natural growth for text scale, multiline input and validation messages.
Use the wrapper's spacing rather than adding repeated field padding. Place
controlled character counts beside labels with accessible contrast; retain
native counters when no controller exists. Search controls use inline hints.
Keep date icons on existing date-picker controls only. Dialogs should scroll
at enlarged text/keyboard sizes and keep actions usable. Preserve specialized
OTP and multiline selection sizing. Reference/verification:
`../07-testing/T186_COMPACT_FORM_CONTROLS.md`.


## T-193 application-wide UX follow-up (2026-12-13)

Login and OTP share the compact introduction, margins, typography and branding.
Verify follows the code; resend/change-number and alternate WhatsApp login are
secondary text actions with full touch targets. OTP blank markers support soft
keyboard backspace and never enter the aggregate code/API value.

All 36 existing mobile form selects explicitly add 4dp horizontal internal padding
on top of existing decoration padding. Retain aligned dropdown popup positioning,
48dp controls, large-text behavior and existing selection/validation. Expanders
use shared rounded borders, a subtle expanded background and 12/0/12/8 child
padding; Vendor Orders drops its extra empty top/bottom padding.

Customer Home groups vendors from owned, relevant order history by vendor ID,
newest order first. It does not infer a relationship from a favorite or discovery
result. Canceled/rejected/failed-only attempts are excluded; successful older
history stays accessible through explicit 20-order pagination. Each card opens
the vendor or associated latest relevant order. Missing display names retain an
accessible generic label and order number. Network errors retain visible history
with an error/retry; permission denial clears it. Account/role changes rebuild the
provider. Checkout completion and existing order notices refresh the panel.

Order/subscription screens explain the next action and use secondary links for
refresh/address creation/recurring-plan alternatives. Existing server quote,
price-review, payment, cutoff, customer-link, confirmation and retry gates remain.
Location editors share explicit geocoding/GPS assistance, installed-map review
and manual coordinates (ADR-042); no automatic save or background tracking.


### T-194 Customer order/subscription composition (2026-12-13)

Use a two-item TabBar for Order/Subscription, with distinct selected state and
48dp minimum targets. Keep mounted drafts on tab changes. Reuse compact product
cards, whole-pack steppers and server-backed vendor hearts. Vendor information
belongs in a compact expandable section, preserving its full contents.

Use one subscription basket, shared schedule and a single Review action followed
by the existing confirmation. Do not show a waiting spinner while the review
merely awaits user confirmation. Keep schedule fields mounted during scrolling;
inline validation must survive long product summaries and 200% text. Review
content scrolls, wraps exact totals and states the address/date/days/slot/payment.
The saved subscription detail/list must represent every product and quantity.


## Compact shared defaults (T-200, 2026-12-15 / ADR-047)

The latest explicit density request supersedes previous roomy spacing defaults,
including the older exclusion of form spacing and exact T-198 spacing. Preserve
all reference colors/artwork/fonts and functional content. Use SbSpacing/SbInsets:
12dp screen insets, 10dp card padding, 8dp list/form gaps and 4dp panel gaps.
SbAppBar is 64dp; decorative entry art is 96dp and shortcuts use 48dp art slots.
Buttons and clickable rows retain at least 48dp targets. No font-size reduction,
text-scaler clamp, amount ellipsis or fixed-height data cards. Metadata uses a
shared wrapping row; order number/date share a column beside status, while amount
and action stay aligned. Noninteractive badges may be compact; chips with actions
keep their normal touch area. Forms retain all validation/consent/help content.
Summary grids derive columns from available width, child count and text scale,
including multiple columns on wide screens at 200%. Narrow/large-text content
stacks naturally. Customer desktop art scaling is capped to avoid oversized tiles.
Admin uses existing Tailwind components: 12dp panels, smaller section/table gaps,
64dp toolbar and responsive metric columns; actionable rows/buttons remain >=48px.
The final density report and host/browser evidence are in T200_COMPACT_UI.md.


## Compact single-choice filters (T-201 / ADR-048)

Use SbFilterBar with SbFilterMenu for wrapping single-choice list filters. Display
the selected value and chevron; keep complete options, counts and a checked current
option in a native menu. Expenses combines View and Source into one bar, using
Entries / Upcoming orders (count) and All sources / App orders / Subscriptions /
Outside entries. At 366dp content width the default bar is 48dp instead of the
previous 160dp chip groups. Retain 48dp controls/menu options, localized group and
selection semantics, full labels and natural wrapping at narrow/200% text. Disable
menus during the same busy/pending states as before. Missing/reloading choices
show the group label and do not invent a selected value. Keep multi-select
weekdays/form choices visible and preserve already-horizontal navigation/status
strips. Source implementation and review: T201_COMPACT_FILTERS.md.

### T-203 compact actions and shared role presentation (ADR-049)

Default SbButton is medium/content width with 36dp visual minimum, padded >=48dp
targets, tighter horizontal/vertical padding, smaller icons/labels/shadows, and
large-text wrapping. Explicit large/form controls remain supported. Wrappers must
shrink in height inside bounded footer slots. Native button themes match density.
Secondary navigation/history/legal/edit actions use underlined text-button links
when less important than the nearby primary action; keep primary saves, approvals,
orders, payments, delivery transitions and critical retries prominent. Do not
automatically restyle action groups by count. Shared RoleMenuDrawer and rounded
bottom-navigation presentation apply to both roles with role-specific routes.

### T-208 reference visual language (2026-12-22, ADR-051)

The supplied Vendor Dashboard/Products/Editor JPEGs guide both app roles: warm
white backgrounds, white rounded cards, orange outlined icons/actions, dark bold
headings, clean field outlines and rounded bottom navigation. Use shared tokens,
components and responsive wrappers. Accessible orange text/gradient stops are
slightly deeper than the artwork so labels meet contrast requirements. Keep
48dp targets and normal text scaling; large values/labels wrap instead of clipping.

Product media uses real uploads first. Matching water-can/bottle category art is
only a missing-photo illustration; other existing category art is retained.
Forms retain input limits and validation; description counts remain visible while
unnecessary numeric counters are hidden in Product Editor. Do not copy reference
sample data, MRP, profit metrics, unsupported actions or tab destinations. Existing
routes, slots, plan locks, stock controls, confirmations and Details links remain.

### T-210 Vendor scope correction (2026-12-22)

Further exact-reference refinement is restricted to Vendor Dashboard, Products
and Create/Edit Product. Use VendorReferenceFrame and Vendor-specific helpers;
do not alter Customer/shared theme styling. Category tabs and data come from
existing APIs; actual uploaded product images take priority. Preserve every
supported field, preset, stock action, guard and confirmation. The user expressly
approved a card Active switch using the existing partial-save API. Keep 48dp
targets and full text scaling; compact actions may use concise visible labels.
