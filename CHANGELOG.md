# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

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
