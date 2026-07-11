# Build the MVP as a native SwiftUI macOS app

The MVP will be a native SwiftUI macOS app rather than a local web app, Electron app, Tauri app, or hybrid shell. Although a web app would likely be faster for a hackathon, the product depends on feeling local, personal, polished, and easy for normal users to open without running a developer server; a native SwiftUI app better supports that positioning and future OS-level capture flows.

## Considered Options

- Local web app: faster to build and easier for canvas UI, but weaker as a consumer-facing local-first product.
- Electron/Tauri app: easier to use web canvas tooling, but weaker as a truly native Mac product.
- Native SwiftUI app: higher implementation cost, but stronger user experience, distribution story, and alignment with local-first private memory.
