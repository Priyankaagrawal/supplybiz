# T-186 login layout follow-up

13 December 2026. User supplied a login screenshot with a large decorative phone
graphic, excessive vertical space, wrapping consent and a stray white surface
behind the disabled Send OTP action. This is a presentation-only, source-only
follow-up; the earlier no-APK restriction remains in effect.

## Changes

- Replace the login-only 150dp circular hero with a compact introduction and
  56dp icon. Omit decorative art at large text sizes to keep the form readable.
  OTP and other shared entry heroes retain their existing design.
- Isolate the consent CheckboxListTile in its own transparent Material surface.
  It no longer paints the shared white ListTile background behind another
  control; full wrapping text and the original consent callback are retained.
- Isolate and clip the expandable legal panel to its own rounded Material.
  Terms, Privacy and published-document navigation remain available.
- Center the fixed +91 prefix without fixed vertical padding; retain input
  formatting, autofill, mobile validation and keyboard behavior.
- Add purpose-specific SMS/chat icons to the existing actions. Preserve both
  channels, loading/cooldown/consent gating and all request callbacks.
- Shorten the footer to role-neutral text for both Customers and Vendors;
  regenerate localized Dart output from the English ARB source.

## Verification

26 focused auth/session/router host tests pass. New cases use bundled Manrope
and vector fonts to verify compact introduction bounds, separation between
consent and Send OTP, valid-number/consent enablement and keyboard resizing at
normal/200% text on a 360x720 viewport. Existing tests cover legal unavailable
states, legal navigation, OTP channel/cooldown/change-number, role selection and
logout. The new geometry tests do not submit OTP requests; all HTTP is synthetic.
Mobile analysis reports no issues.

Two one-off actual-widget renders were reviewed at normal and 200% text:
`build/login-layout-20261213/login-1x.png` and `login-2x.png`. These are host
fixtures, not native-device screenshots or screenshot baselines. Logs are in
the same folder. The initial geometry run used the test harness default font;
the final run loads the actual bundled fonts and passes the original bounds.

Authentication/session controllers, API endpoints and payloads, consent rules,
OTP behavior, routes and backend/database code were not changed. Existing
disabled actions remain disabled until the existing requirements are met.

No APK build, export, packaging or handset install was performed. Current APKs
predate this fix. Physical-device/visual acceptance remains pending; this
follow-up is READY_FOR_VERIFY, not DONE/manual PASS.
