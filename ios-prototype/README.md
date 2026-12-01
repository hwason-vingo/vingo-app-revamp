# Vingo home prototype · iOS app

A small native app that runs the clickable prototype on an iPhone: the onboarding flow (welcome carousel,
log in, pick interests, welcome splash) followed by the 13 home-screen iterations. Onboarding plays on
every launch; "Browse first" skips it, and the iteration list has "Replay onboarding".
It bundles `VingoPrototype/Prototype/index.html` plus its images, so everything works offline
(fonts fall back to system fonts without a connection).

This folder is separate from the Expo app. It is not the generated `ios/` folder, and nothing here
is used by `expo start` or EAS.

## Run it on your iPhone

1. On a Mac with Xcode 15 or newer, open `ios-prototype/VingoPrototype.xcodeproj`.
2. Select the **VingoPrototype** target, open **Signing & Capabilities**, and pick your Apple ID under
   **Team** (a free Apple ID works; Xcode → Settings → Accounts to add one).
3. If Xcode says the bundle identifier is taken, change `com.vingo.homeprototype` to something unique,
   for example `com.<yourname>.vingoprototype`.
4. Plug in your iPhone, pick it as the run destination, and press **Run** (⌘R).
5. First run only: on the phone, open Settings → General → VPN & Device Management, trust your developer
   certificate, and turn on Developer Mode if iOS asks (Settings → Privacy & Security → Developer Mode).

With a free Apple ID the app keeps working for 7 days; run it again from Xcode to refresh it.

## Updating the prototype

The same page is published as a web link. To refresh the app with a newer build, replace
`VingoPrototype/Prototype/index.html` and `VingoPrototype/Prototype/img/` with the new files and run again.
