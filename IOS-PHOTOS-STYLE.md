# Immich, iOS Photos style

A personal build of the Immich mobile app (based on Immich **v3.4.2**) restyled to look and feel like the iPhone Photos app. Backup and sync code is unchanged from upstream.

## What changed

- `mobile/lib/theme/ios_photos_style.dart`: iOS system colours, glass surfaces, press-and-spring buttons.
- Theme: system font, iOS colours, no ripples, slide-in pages with swipe back.
- Floating glass tab bar (Library, Albums, Collections) with a round Search button.
- Tighter photo grid, large bold titles, toolbar buttons in a glass capsule.
- Photo viewer: glass back button and glass action capsules.

## Building

`.github/workflows/ios-photos-style-ipa.yml` builds an unsigned IPA on every push to `main` (or from the Actions tab with "Run workflow"). Download it from the run's Artifacts and sign it on install with Sideloadly using your Apple ID.

## Updating to a new Immich release

The first commit is the unchanged upstream snapshot and the second holds the restyle. To move to a new release, take a fresh snapshot of the new tag and re-apply the restyle commit, keeping the app version in line with the server version.
