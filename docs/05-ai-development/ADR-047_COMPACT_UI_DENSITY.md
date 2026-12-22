# ADR-047: Consistent compact UI spacing

Accepted by explicit user request, 2026-12-15. Tighten shared screen/card/form/list
spacing, headers, decorative art and button surrounds across Customer, Vendor and
Admin. Group related record metadata in fewer rows. Keep current colors, imagery,
typography, navigation, API/state/business rules and all visible data/actions.
This supersedes the prior roomy spacing defaults and T-198 exact spacing only.
Maintain >=48dp interactive targets, scalable text, wrapping monetary values,
labels/errors/consents, keyboard access and natural card height. Small noninteractive
badges may shrink. No fixed-height content clipping, text-scale clamp or removed
information to achieve density. Use shared components/tokens; desktop/tablet grids
use available width while narrow/200% layouts reflow. No backend or APK change.
