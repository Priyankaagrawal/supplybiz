# T-195 - Customer dashboard reference design

2026-12-13. Source only, READY_FOR_VERIFY. User requested the supplied Customer
dashboard design and vendor linking only when a request is pending.

The Customer Home uses a white/orange brand header, location selector, favourites
and notification badge, personalized peach welcome, search, rounded category tiles,
Explore Services banner, pastel quick actions, Your vendors and real dated delivery
statuses. Small screens and large text reflow; targets remain at least 48dp.
Artwork is local Flutter vector icon composition; it is an adaptation of the
reference rather than a photographic copy. Existing Customer shell navigation stays.

Only actual server categories and availability are displayed. Quick actions open
existing vendor discovery/order, Orders, Favourite Vendors and Addresses routes.
The reference's example wallet/add-money, member and spend numbers are not backed
by this Home API; no fake balances, new financial functionality or service
eligibility was introduced. Existing one-time/subscription flows are preserved.

The former always-present empty link expansion is removed. Home mounts its link
panel only when requests are nonempty or a durable pending decision needs retry.
An empty initial read, loading or failed read alone does not reveal the panel.
Home still watches the account-scoped provider and refreshes it on app resume and
pull refresh, so new requests appear even while the panel is absent. The shared
consent/retry component and backend are unchanged.

Changed source: apps/mobile/lib/features/home/home_page.dart and new
home_dashboard_widgets.dart; English ARB and regenerated localization outputs;
apps/mobile/test/features/home/home_test.dart; screen specification, task log and
changelog. No API/schema/dependency changes in T-195. Earlier T-194 changes remain.

Validation:
- 31 focused Home, ordered-vendor, customer-link and real-shell subscription
  navigation tests pass: build/customer-dashboard-tests-pass.log.
- Includes hidden empty/error link states, request appearance after resume,
  disappearance after the final request clears, account/role isolation, existing
  consent/durable retries, live location/category navigation, and disabled
  coming-soon categories. Layout exercised at 320/390/840dp, 100% and 200% text,
  scrolling through the full dashboard.
- Flutter mobile analysis: no issues, build/customer-dashboard-analysis.log.
- Source-only synthetic render: build/customer-dashboard-preview.png. Reviewed
  with bundled fonts/icons; no screenshot baseline generated or changed.
- The first run's old category-widget finder was updated to the new tile while
  retaining its disabled-category assertion; failures retained in build logs.

No APK built/exported/packaged or installed. No new tunnel, live DB migration,
backend deployment, production release or manual acceptance. Physical Android
review, TalkBack and visual comparison with real account data remain pending.
