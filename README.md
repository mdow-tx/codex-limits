# Codex Limits

Codex Limits is a small native macOS menu bar utility for watching Codex usage limits.

It reads local Codex auth from Keychain or `~/.codex/auth.json`, calls Codex's structured usage endpoint, and shows:

- the lowest active limit in the menu bar
- 5-hour and weekly remaining percentages for General and any additional Codex metered limits
- reset times
- credit status
- available rate-limit reset credits
- configurable refresh interval
- local trend history with hoverable time-series charts
- optional low-limit notifications
- copyable debug diagnostics with no tokens or credentials, including plan/status metadata when Codex returns it

The app does not use screenshots, OCR, or screen recording.

## Requirements

- macOS 14 or newer
- The ChatGPT desktop app for macOS, signed in to Codex. The separate Codex app icon is also supported where available.

Xcode command line tools are only required if you build from source. They are not required when installing a prebuilt release app.

## Install From A Release

1. Download the latest `Codex-Limits-*.zip` from GitHub Releases.
2. Unzip it.
3. Move `Codex Limits.app` to Applications.
4. Open it once. If macOS blocks the ad hoc signed build, right-click the app and choose Open.

## Build

```sh
swift build
swift test
```

## Probe

```sh
swift run codex-limits-probe
```

The probe prints the parsed `RateLimitSnapshot` JSON or a clear error.

## Run

```sh
./scripts/create-app-bundle.sh
open ".build/development.noindex/Codex Limits.app"
```

The menu bar app refreshes on launch, every 5 minutes by default, and whenever you click Refresh. Scheduled refreshes allow macOS up to 15 seconds of timer flexibility to reduce wakeups.

The app and probe honor an absolute `CODEX_HOME` in their launch environment. A custom home uses its own Keychain lookup, auth.json, snapshot and trend history, and skips the shared desktop cache. Launching from Finder normally uses the default `~/.codex`. This utility does not parse Codex configuration or access memory-only sessions.

To launch Codex Limits automatically, add it in System Settings:

```text
System Settings -> General -> Login Items -> Add Codex Limits.app
```

## App Controls

- Refresh: manually refreshes usage.
- Refresh interval: choose 1, 5, 10, or 15 minutes.
- Low-limit notifications: off by default; when enabled, alerts below 25%, 10%, and 5%.
- Copy Debug Info: copies version, refresh status, sanitized errors, and current limits. It does not include tokens or credentials.

## Package

```sh
./scripts/package-local.sh
```

This creates `dist/Codex Limits.zip`, adds a local icon, and signs the app ad hoc for local use. The temporary app bundle is removed after packaging so release builds do not accumulate in the macOS launcher.

Keep only the installed copy in `/Applications`. Store rollback builds as ZIP archives outside Applications, not renamed `.app` bundles. Extract releases into a temporary location, replace the installed app after quitting it, and remove the extracted copy afterward.

## Publish A GitHub Release

```sh
./scripts/release-github.sh v1.0.0
```

This packages the app, creates a tag, pushes it, and attaches the zip to a GitHub Release. The repository also includes a tag-based GitHub Actions workflow that can build and attach the release artifact from GitHub-hosted macOS runners.

## Signing

Local and GitHub release builds are ad hoc signed, so users may need to right-click and choose Open the first time. A frictionless public release requires Apple Developer ID signing and notarization. Users do not need to sign the app themselves.

## Privacy

Codex Limits reads Codex auth from Keychain when available, falling back to `~/.codex/auth.json`, to make the same structured usage request that Codex uses. This is shared with Codex in the ChatGPT desktop app. It does not store tokens or credentials. It only stores parsed, non-secret usage snapshots and local history under:

```text
~/Library/Application Support/Codex Limits/
```

Do not publish local build output, packaged apps, copied snapshots, history files, or auth files.
