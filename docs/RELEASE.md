# App Store checklist

Checked December 26, 2026. This is research, not legal advice.

## Parental controls
The game needs no parental controls API to work, and App Review asks for none. Screen Time limits and Ask to Buy
apply to it automatically. `FamilyControls` is for apps that manage devices, and `PermissionKit` mostly for apps
where children communicate, so neither fits.

**Settle before release: age-signal laws.** Laws in Texas (in force, under appeal) and California (from
January 1, 2027) seem to cover every app, even one with no age-related features, and more states follow in 2027.
Ask a lawyer whether a free, offline app that collects nothing must request an age signal. If so, use Apple's
[Declared Age Range API](https://developer.apple.com/documentation/declaredagerange) only where
[`requiredRegulatoryFeatures`](https://developer.apple.com/documentation/declaredagerange/agerangeservice/requiredregulatoryfeatures)
asks for it, store nothing, and review the privacy text.
Apple's overview: [age assurance](https://developer.apple.com/support/age-assurance/).

## In App Store Connect
1. Fill in the age rating, then choose Made for Kids, 5 and under. This cannot be changed after approval.
2. Decide whether the sleep timer counts as "Parental Controls" in the age rating questions.
3. Add a public privacy policy link (`PRIVACY.md` on GitHub works) and choose "we do not collect data".

## Before each release
- Play every meal by tapping only: `-recipe <name> -autoplay YES`.
- Swipe up once from the bottom edge: the home bar may appear, but the game must stay open.
- If networking or any SDK is ever added, look at COPPA and the Kids Category rules again first.
