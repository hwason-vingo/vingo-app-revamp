# Vingo home prototype · iOS app

A small native app that runs the clickable prototype on an iPhone: the onboarding flow, then the 13
home-screen iterations. The onboarding is the motion prototype from the `onboarding-flow-prototype` branch
(`prototypes/onboarding/flow`), copied into `Prototype/onboarding/` unchanged apart from fitting the screen,
bundling the splash Lottie inline, and handing over to the home iterations instead of its static Home image.
It plays on every launch; the iteration list has "Replay onboarding".

After onboarding the app opens on the **final homepage**, built from the Figma page "Dev handoff · Final homepage"
(mock 936:1181): header with 11 themed category tabs, education banner carousel, Picked for you, Browse
categories, Recently viewed, sell banner, Collector boxes, Sold near you, Sell categories and the floating nav.
The 13 exploration iterations are still in the pill at the top (arrows or the list).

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
