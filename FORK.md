# Personal build (org.pampanet.ext.moonlight.ios)

This fork builds upstream [moonlight-ios](https://github.com/moonlight-stream/moonlight-ios)
for personal iPhone/iPad use and ships it through TestFlight.

All fork changes live in **new files only**, so merging upstream never conflicts:

| File | Purpose |
|---|---|
| `Config/Fork.xcconfig` | Bundle ID `org.pampanet.ext.moonlight.ios`, team `JY6NKK6R7K`, automatic signing. Applied as an override (`-xcconfig`), not referenced by the project. |
| `Config/make-fork-icon.swift` | Draws the upstream icon with a pampanet.org badge in the bottom-right corner (logo in `Config/branding/`). |
| `Limelight/Images.xcassets/AppIconFork.appiconset` | Generated icon. It's a new folder inside the existing asset catalog, and the xcconfig selects it with `ASSETCATALOG_COMPILER_APPICON_NAME`. |
| `fastlane/Fastfile` | `deps`, `fork_icon`, `sync_upstream`, `build`, `beta`, `create_app` lanes. |
| `fastlane/.env.example` | Template for the App Store Connect API key (copy to `fastlane/.env`). |

## One-time setup

1. **Remotes**: keep upstream as `upstream` and push to your own fork:
   ```bash
   git remote rename origin upstream
   git remote add origin git@github.com:<you>/moonlight-ios.git
   ```
2. **App Store Connect API key**: create a Team Key with the *App Manager* role
   (App Store Connect → Users and Access → Integrations), save the `.p8` file
   outside the repo, then `cp fastlane/.env.example fastlane/.env` and fill in
   `ASC_KEY_ID`, `ASC_ISSUER_ID` and `ASC_KEY_PATH`. `fastlane/.gitignore` and
   `Config/.gitignore` ignore `.env*`, `*.p8`, `*.p12`, `*.cer`, `*.mobileprovision`
   and `*api_key*.json`. Upstream's root `.gitignore` doesn't, so on a fresh clone
   also add those patterns to `.git/info/exclude` (local only).
3. **App record**: TestFlight needs an app in App Store Connect with this bundle ID.
   Either create it in the web UI (My Apps → + → New App, bundle ID
   `org.pampanet.ext.moonlight.ios`, any unique name, SKU of your choice), or run
   `FASTLANE_USER=<apple id> fastlane ios create_app`. The ASC API cannot create apps,
   so this step needs an Apple ID login.
4. **TestFlight group**: in the app's TestFlight tab, add yourself to an internal
   testing group, and turn on automatic distribution so every upload lands on your devices.

Set a UTF-8 locale for fastlane (add to `~/.zshrc`):
```bash
export LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
```

## Day to day

```bash
fastlane ios sync_upstream   # merge upstream/master, update submodules, re-download libs/, regenerate icon
fastlane ios beta            # archive, sign, upload to TestFlight
```

`build` / `beta` options: `skip_deps:true` (reuse the current `libs/`),
`build_number:<n>`, `changelog:"..."`, `wait:true` (wait for TestFlight processing).

Build numbers are timestamps (`YYYYMMDD.HHMM`), so every upload has an increasing
build number with no API lookups. The marketing version tracks upstream's `MARKETING_VERSION`.

Signing is fully automatic. `xcodebuild -allowProvisioningUpdates` registers the App ID
and creates or renews the distribution certificate and profile, using the API key, or
the Apple account signed in to Xcode if no key is configured. No `match` repo is needed.

## Running from Xcode

The project itself still says `com.moonlight-stream.Moonlight` with upstream's team.
To run on a device straight from Xcode, change the team and bundle ID under
Signing & Capabilities locally and **don't commit** that change, or discard it with
`git checkout Moonlight.xcodeproj`. Command-line builds can use the override directly:
```bash
xcodebuild -project Moonlight.xcodeproj -scheme Moonlight -xcconfig Config/Fork.xcconfig ...
```
