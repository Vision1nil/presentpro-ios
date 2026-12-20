# PresentPro for iOS

A SwiftUI prototype for rehearsing a talk in front of an iPhone. It uses Apple Vision to track body and hand positions, a Core ML classifier to recognize gestures, and on-device speech recognition to measure pacing and filler words.

[Web application](https://github.com/Vision1nil/presentpro-web-public) · [How feedback works](PresentPro/ViewModels/FeedbackChatViewModel.swift) · [Tests](PresentProTests)

## What works and what is unfinished

| Area | Current scope |
| --- | --- |
| Self-practice | Camera framing, gesture analysis, speech statistics and editable transcript review |
| Accounts | Email sign-in, profile data and practice summaries through Supabase |
| Coaching | The client prepares a feedback request after consent. The separate `coach-feedback` Edge Function is absent from this snapshot, so generated feedback requires your own implementation. |
| Improvement plans | The personalized plan screen is a placeholder. |

The iOS prototype has its own Supabase schema. Use a separate development project from the web application.

## Open in Xcode

1. Open `PresentPro.xcodeproj` in Xcode 26 or later. Allow Swift Package Manager to resolve the pinned dependencies.
2. Choose the **PresentPro** scheme and an iOS 26 simulator. Run once to see the setup screen. The app target supports iOS 17 and later. The test targets use iOS 26.
3. For sign-in, apply the [SQL migrations](supabase/migrations) in filename order to an empty Supabase development project. Enable email authentication.
4. Copy the configuration template from the repository root.

   ```sh
   cp PresentPro/Config/Secrets.xcconfig.example PresentPro/Config/Secrets.xcconfig
   ```

5. Replace the project reference and publishable key in the copy. Keep both `$(PP_SLASH)` expressions because Xcode treats a literal double slash as a comment. Rebuild the app.

For camera and speech testing, choose your own signing team and unique bundle identifier, then run on an iPhone. Allow camera, microphone and speech recognition access. On-device speech recognition must be available for the selected language.

## Data flow

Vision and Core ML analyze frames on the device. [TranscriptStore](PresentPro/Services/TranscriptStore.swift) saves transcripts in SwiftData and prunes records older than seven days on launch and save. [SupabaseService](PresentPro/Services/SupabaseService.swift) sends account data and session statistics, including filler phrases and their timing, to your project. The feedback request can include transcript text, session context, metrics and conversation history. Review the [request model](PresentPro/Models/CoachFeedbackRequest.swift) before connecting a function.

Only use a publishable client key in the app. The compiled bundle exposes build settings used in its Info.plist. Keep service-role, model provider and signing secrets outside this repository.

## Run the tests

Choose **Product → Test** in Xcode or use an installed simulator name.

```sh
xcodebuild test -project PresentPro.xcodeproj -scheme PresentPro \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

Tests cover gesture rules, pose encoding, speech statistics, transcript storage and app launch. Device permissions and live accounts need separate testing.
