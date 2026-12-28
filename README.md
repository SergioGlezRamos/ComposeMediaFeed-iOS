# ComposeMediaFeed for iOS

A short-video iPhone app built with SwiftUI, and the native counterpart of [ComposeMediaFeed for Android](https://github.com/SergioGlezRamos/ComposeMediaFeed). It runs entirely on the device: there is no server, and likes, comments, saved videos and recorded clips are stored locally.

## Features

- Vertical "For you" and "Following" feeds, with preloading of neighbouring videos, double tap to like, and pause.
- Comments, creator profiles, search and following.
- Recording of clips up to one minute long, published to your own profile.
- Profile with published, saved and liked videos.
- Light, dark or system theme, and playback settings.

Sign-in is simulated: it validates the input and creates a local profile, without sending or storing the password. Inbox notifications, creators and initial comments are demo content. The app's interface is in Spanish.

## Tech stack

Swift 6 with strict concurrency · SwiftUI · SwiftData · Observation · AVFoundation · Swift Testing. No third-party dependencies.

## Structure

| Folder | Contents |
|---|---|
| `App` | Entry point, router and tab bar |
| `Model` | SwiftData models and number/date formatting |
| `Data` | Media library, session, settings, clip storage and demo content |
| `Player` | Video pager, reusable players and profile grid |
| `DesignSystem` | Theme and shared components |
| `Features` | One folder per screen or flow |

Screens read the SwiftData models directly and update when they change. Every change goes through `MediaLibrary`.

The player shares three `AVQueuePlayer` instances between the visible page and its neighbours (`SlotPool`), so moving forward one video only loads one new one.

## Build

Requires Xcode 27. The app runs on iOS 26 and above.

Open `MediaFeed.xcodeproj` and run the `MediaFeed` scheme. To install it on an iPhone, choose your team in *Signing & Capabilities*; you may also need to change the bundle identifier. The camera is not available in the simulator.

## Tests

Run them from Xcode with ⌘U. They also run on GitHub Actions.

## Branches

The project uses GitFlow: `main` holds the released versions, `develop` is the integration branch, and work happens in `feature/*` and `release/*` branches.
