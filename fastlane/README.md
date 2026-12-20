fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## iOS

### ios deps

```sh
[bundle exec] fastlane ios deps
```

Update submodules and download the prebuilt dependencies (libs/)

### ios fork_icon

```sh
[bundle exec] fastlane ios fork_icon
```

Regenerate the fork app icon (upstream icon + pampanet.org corner badge)

### ios sync_upstream

```sh
[bundle exec] fastlane ios sync_upstream
```

Merge the latest upstream moonlight-ios into the current branch, then refresh deps and the fork icon

Options: branch (default master)

### ios build

```sh
[bundle exec] fastlane ios build
```

Archive and export a signed App Store Connect IPA into fastlane/build

Options: skip_deps:true, build_number:<n>

### ios beta

```sh
[bundle exec] fastlane ios beta
```

Build and upload to TestFlight

Options: skip_deps:true, build_number:<n>, changelog:"...", wait:true

### ios create_app

```sh
[bundle exec] fastlane ios create_app
```

One-time: register the App ID and create the App Store Connect app record

Needs an Apple ID login (FASTLANE_USER); the ASC API cannot create apps.

Options: name:"Moonlight (pampanet)"

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
