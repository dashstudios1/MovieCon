# MovieCon setup (Xcode 16 or later)

## 1. Create two projects
- **MovieCon**: iOS > App, SwiftUI. Add `MovieConApp.swift`, `BookingView.swift`.
- **MovieCon Reciever**: macOS > App, SwiftUI. Add `MovieConRecieverApp.swift`. Set Minimum Deployments to macOS 15.0.

In both, delete the template's `ContentView.swift` and `...App.swift` files.

In both, under Build Settings, set **Swift Language Version** to 5. If you see **Default Actor Isolation**, set it to `nonisolated`.

## 2. Add to both targets (Info tab)
- **Privacy - Local Network Usage Description**: `MovieCon uses your network to send session bookings.`
- **Bonjour services** (array): `_moviecon._tcp` and `_moviecon._udp`

## 3. Mac only
Signing & Capabilities > App Sandbox: tick **Incoming Connections (Server)** and **Outgoing Connections (Client)**.

## 4. Run
Open the Mac app, then the iPhone app, with both on the same Wi-Fi. Tap **Allow** on the local network prompts. The Book button turns on once they connect.

## Limits
- The Mac app must be open to receive bookings.
- It accepts any nearby device using this app's service, so add a pairing code before real-world use.
