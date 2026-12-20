# PresentPro for iOS

- Read [README.md](README.md) for the supported toolchain, setup, data flow and unfinished features.
- Keep SwiftUI views in PresentPro/Features, state in view models, hardware access in Services, and deterministic analysis in Engine.
- Keep live processing on device. Require explicit consent before sending transcript data for post-session coaching.
- Keep signing credentials, service keys, recordings and real user data out of commits.
- Run the PresentPro scheme tests on an iOS 26 simulator. Check camera and speech changes on a device.
