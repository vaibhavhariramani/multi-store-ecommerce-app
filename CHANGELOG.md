# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Fixed
- Checking out in one shop's cart no longer also orders items from other shops.
- Tapping a category on the home screen lists its shops, and tapping one inside
  a shop lists that shop's products, instead of an empty or endless page.
- Checkout no longer offers online payment before its server side exists.
- Placing an order in a shop's cart opens My Orders.
- Signing in from the Profile or Favorites tab, or to finish deleting an account,
  returns to that tab instead of an error page.

### Added
- Emulator mode (`--dart-define=USE_FIREBASE_EMULATOR=true`) that runs the
  app against the local Firebase Emulator Suite.
- `tool/seed`: seeds the emulators with a demo customer, four Jaipur shops,
  32 products, banners and past orders.
- `tool/screenshots`: Playwright script that captures the README screenshots
  at 2x in light, dark and desktop layouts.
- Docker image with the web app and seeded emulators, published to GHCR.
- CI, release-on-tag, GitHub Pages and container workflows; Dependabot.
- MIT license, contributing guide, code of conduct, security policy and this
  changelog.

### Removed
- `how to run.txt` (outdated `--no-sound-null-safety` commands; the README
  covers running the app).
- Editor and AI-assistant tool folders that were tracked by mistake.

### Already in the app before this changelog started
- Multi-shop customer app: sign-in (email, phone OTP, Google), home with
  banners, categories and nearby shops, per-shop storefronts, search, one
  cart across shops, cash on delivery, order history, favourites,
  notifications, profile and light/dark themes.
