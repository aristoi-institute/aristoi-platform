# ADR-004: Client Application Architecture

**Status**: Proposed

**Date**: 2026-02-02

## Context

The Aristoi platform requires a native application shell for several reasons:

1. **Vault operations**: Client-side encryption requires secure key storage (system keychain) and access to encryption primitives (XChaCha20-Poly1305, Argon2id with 1GB memory)
2. **Offline-first**: The app must function without network connectivity
3. **Auth flexibility**: Browser-based auth patterns (cookies, OAuth, sessions) are the most battle-tested
4. **WebView embedding**: Need to display ad-hoc web content (prototypes, GitHub repos, external tools)
5. **Accessibility**: Must have mature, well-tested accessibility APIs

The core web application (SvelteKit) is already specified in ADR-001. This ADR addresses the native shell that wraps it.

## Decision Drivers

From CLAUDE.md and technical constraints:

- **Security**: Vault operations require secure, auditable code
- **Accessibility**: Must support screen readers, keyboard navigation, high contrast
- **Open Source**: Must use OSS in appropriate roles
- **Pragmatism**: Working code beats architectural purity
- **Cross-platform**: Windows, macOS, Linux minimum

## Options Considered

### Option 1: Electron

**What it is**: Chromium + Node.js bundled together. The most widely-used desktop web-app framework.

| Aspect | Assessment |
|--------|------------|
| Auth integration | Excellent. Full browser auth stack (cookies, OAuth, WebAuthn) |
| Vault operations | Excellent. Node.js APIs for filesystem, crypto, keychain via node-keytar |
| Accessibility | Excellent. Chromium's accessibility is best-in-class |
| Bundle size | Poor. 100-150MB minimum |
| OSS license | MIT |
| Maturity | Excellent. Powers VS Code, Slack, Discord, 1Password |
| Security | Good. Isolated renderer processes, context isolation available |

**Pros**:
- Battle-tested at massive scale (VS Code, Slack, 1Password)
- Consistent rendering across platforms (same Chromium everywhere)
- Rich ecosystem (electron-forge, electron-builder)
- Full Node.js API access for vault operations
- Excellent accessibility support inherited from Chromium
- Auth "just works" - it's a real browser

**Cons**:
- Large bundle size
- Memory usage can be high
- Must stay current with Chromium security updates

### Option 2: Tauri

**What it is**: Rust-based framework using system WebViews.

| Aspect | Assessment |
|--------|------------|
| Auth integration | Good. WebView supports browser auth patterns |
| Vault operations | Excellent. Rust backend, can call system crypto |
| Accessibility | Variable. Depends on system WebView (inconsistent) |
| Bundle size | Excellent. ~10MB |
| OSS license | MIT/Apache 2.0 |
| Maturity | Good. v1.0+, growing ecosystem |
| Security | Excellent. Rust memory safety, minimal attack surface |

**Pros**:
- Much smaller bundle
- Rust backend is excellent for cryptographic operations
- Security-first design
- Native look-and-feel per platform

**Cons**:
- **Inconsistent rendering**: Different browser engines per platform
  - macOS: WKWebView (Safari/WebKit)
  - Windows: WebView2 (Edge/Chromium)
  - Linux: webkit2gtk (WebKit)
- Accessibility varies by platform WebView
- Smaller ecosystem
- Cross-platform testing more complex

### Option 3: Custom WebView Wrapper

**What it is**: Minimal native app using platform WebViews directly.

| Aspect | Assessment |
|--------|------------|
| Auth integration | Good. WebViews support auth |
| Vault operations | Variable. Need native code per platform |
| Accessibility | Variable. Platform-dependent |
| Bundle size | Excellent. Very small |
| Complexity | High. Different code per platform |

**Pros**:
- Smallest possible bundle
- Maximum platform integration

**Cons**:
- Must maintain separate code per platform
- Inconsistent WebView capabilities
- Complex build/test matrix

### Option 4: NW.js

**What it is**: Similar to Electron but different architecture (Node.js context in renderer).

| Aspect | Assessment |
|--------|------------|
| Maturity | Medium. Less active than Electron |
| Ecosystem | Smaller than Electron |

**Analysis**: No significant advantages over Electron for our use case. Smaller community.

### Option 5: CEF (Chromium Embedded Framework)

**What it is**: C/C++ library for embedding Chromium.

| Aspect | Assessment |
|--------|------------|
| Flexibility | Maximum |
| Complexity | Very high |

**Analysis**: Overkill for our needs. Electron provides similar capabilities with much less complexity.

## Analysis

### The Accessibility Question

For Aristoi, accessibility is not optional. We serve users with diverse cognitive styles.

- **Electron/Chromium**: Best-in-class accessibility. Same accessibility APIs across all platforms. Screen readers work consistently.
- **Tauri/System WebViews**: Accessibility varies by platform. Safari's VoiceOver integration is excellent, but webkit2gtk on Linux has gaps.

This is a significant factor favoring Electron despite its size.

### The Auth Question

User's insight: "auth and everything is mostly just like piggybacking on browser methods which are the most widely utilized and so the most widely tested"

This is correct. Both Electron and Tauri support browser auth patterns. However:

- Electron IS Chromium, so all auth mechanisms work identically to Chrome
- Tauri uses system WebViews, which mostly work but can have edge cases

For Lucia Auth (session-based, cookies), both work fine. For future OAuth/OIDC flows, Electron provides more predictable behavior.

### The Vault Operations Question

The vault client library needs:

1. **System keychain access**: Store master key securely
2. **Argon2id with 1GB memory**: Key derivation
3. **XChaCha20-Poly1305**: Encryption/decryption
4. **Secure memory handling**: Zero sensitive data after use

**Electron**: Use Node.js crypto (libsodium bindings), node-keytar for keychain.

**Tauri**: Rust backend is ideal for crypto (ring, sodiumoxide crates). Excellent security properties.

Both can do this well. Tauri has a theoretical edge for crypto operations due to Rust's memory safety.

### The Bundle Size Question

| Framework | Typical Size |
|-----------|-------------|
| Tauri | ~10-20MB |
| Electron | 100-150MB |

Electron is larger. However:
- Modern connections handle this fine
- App Store / download is one-time
- VS Code, 1Password, Slack all ship Electron successfully

Size is a real cost but not disqualifying.

### The "Forked Browser" Interpretation

The user mentioned "forked version of an open source web browser." Interpretations:

1. **Literally fork Chromium/Firefox**: Massive undertaking (millions of lines of C++). Not practical for this team.

2. **Use Electron (Chromium-based)**: Electron embeds a specific Chromium version. You control which version and can customize behavior via Electron APIs. This is effectively a "controlled fork" without maintaining browser source code.

3. **Use Tauri with system WebViews**: Not really a fork - uses whatever the OS provides.

Electron is the pragmatic interpretation of "controlled browser environment with our customizations."

## Recommendation

**Electron**, with the following configuration:

### Why Electron

1. **Consistent accessibility**: Same Chromium accessibility across all platforms
2. **Auth compatibility**: Real browser auth stack, no surprises
3. **Vault operations**: Node.js ecosystem for crypto (libsodium bindings), keychain access
4. **Battle-tested**: Powers security-critical apps (1Password, Bitwarden)
5. **Pragmatic**: We ship faster with known technology

### Why Not Tauri (for now)

Tauri is excellent technology with real advantages (size, Rust safety). However:

- Accessibility inconsistency across platforms is a deal-breaker for Aristoi
- Rendering differences make testing more complex
- We can always migrate later if Tauri's ecosystem matures

### Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                        Electron Main Process                         │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  Vault Client Library                                         │   │
│  │  - Key derivation (Argon2id via libsodium)                   │   │
│  │  - Encryption/Decryption (XChaCha20-Poly1305)                │   │
│  │  - System keychain integration (node-keytar)                 │   │
│  │  - Secure memory handling                                     │   │
│  └──────────────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  Auth Bridge                                                  │   │
│  │  - Session management                                         │   │
│  │  - Cookie handling (linked to web app)                       │   │
│  │  - OAuth flow coordination                                    │   │
│  └──────────────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  Native Integration                                           │   │
│  │  - Push notifications                                         │   │
│  │  - File system access (for offline storage)                  │   │
│  │  - Hardware key support (future)                             │   │
│  └──────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
                                    │
                         IPC (contextBridge)
                                    │
┌─────────────────────────────────────────────────────────────────────┐
│                      Electron Renderer Process                       │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  Primary WebView: Aristoi Web App                             │   │
│  │  - SvelteKit application                                      │   │
│  │  - Tailwind CSS + Bits UI                                     │   │
│  │  - Lucia Auth (sessions)                                      │   │
│  └──────────────────────────────────────────────────────────────┘   │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │  Secondary WebViews (as needed)                               │   │
│  │  - External prototypes                                        │   │
│  │  - GitHub repos                                               │   │
│  │  - Documentation                                              │   │
│  │  - Third-party tools                                          │   │
│  └──────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### Security Configuration

```javascript
// Main process security settings
const mainWindow = new BrowserWindow({
  webPreferences: {
    nodeIntegration: false,        // No Node.js in renderer
    contextIsolation: true,        // Isolate preload scripts
    sandbox: true,                 // Sandbox renderer process
    webviewTag: false,             // Disable <webview> tag (use BrowserView)
    enableRemoteModule: false,     // Disable remote module
  }
});
```

### Key Dependencies

| Purpose | Package | Notes |
|---------|---------|-------|
| Electron framework | electron | v28+ for latest security |
| Build tooling | electron-forge | Official build system |
| Keychain | keytar | Cross-platform keychain access |
| Crypto | libsodium-wrappers | Argon2id, XChaCha20-Poly1305 |
| Auto-update | electron-updater | Secure update mechanism |
| Accessibility testing | @axe-core/playwright | Automated a11y testing |

### Development Workflow

```
┌─────────────────────────────────────────────────────────────────────┐
│                      Development Mode                                │
│                                                                      │
│  Electron shell → loads http://localhost:5173 (SvelteKit dev)       │
│                                                                      │
│  Benefits:                                                           │
│  - Hot reload on web changes                                        │
│  - Can test web app in browser too                                  │
│  - Electron-specific features work                                  │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                      Production Build                                │
│                                                                      │
│  Electron shell → bundles built SvelteKit static files              │
│                                                                      │
│  Build outputs:                                                      │
│  - macOS: .dmg (signed, notarized)                                  │
│  - Windows: .exe installer (signed)                                 │
│  - Linux: .AppImage, .deb, .rpm                                     │
└─────────────────────────────────────────────────────────────────────┘
```

## Consequences

### Positive

- Consistent, accessible experience across all platforms
- Browser auth patterns work naturally
- Full Node.js API for vault operations
- Large ecosystem of Electron tooling
- Battle-tested in security-critical apps
- Can load external web content in isolated WebViews

### Negative

- Large bundle size (~150MB)
- Higher memory usage than native
- Must keep Electron updated for security patches
- Chromium update cycle to track

### Mitigations

- Use electron-updater for seamless security updates
- Monitor Electron releases for CVEs
- Memory usage acceptable for modern devices
- Delta updates reduce download size for updates

## Alternatives Considered but Rejected

| Alternative | Reason for Rejection |
|-------------|---------------------|
| Web-only (PWA) | Cannot access system keychain, no reliable offline for vault |
| Tauri | Accessibility inconsistency across platform WebViews |
| React Native | Not designed for desktop; web/desktop hybrid awkward |
| Flutter Desktop | Less mature for desktop; Dart ecosystem smaller |

## Mobile & Tablet Strategy

### Core Principle: Same Web App, Different Shells

Web browsers run on phones and tablets. This is a solved problem.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         PLATFORM MATRIX                                      │
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                     SHARED: SvelteKit Web App                        │   │
│  │  • Same codebase                                                     │   │
│  │  • Responsive design (adapts to screen size)                        │   │
│  │  • Touch-friendly on mobile, precise on desktop                     │   │
│  │  • Same Lucia Auth, same API                                        │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                    │                                        │
│        ┌───────────────────────────┼───────────────────────────┐           │
│        │                           │                           │           │
│        ▼                           ▼                           ▼           │
│  ┌───────────────┐         ┌───────────────┐         ┌───────────────┐    │
│  │   DESKTOP     │         │   TABLET      │         │   PHONE       │    │
│  │               │         │               │         │               │    │
│  │  Electron     │         │  iOS/Android  │         │  iOS/Android  │    │
│  │  (Chromium)   │         │  Native Shell │         │  Native Shell │    │
│  │               │         │  + WKWebView/ │         │  + WKWebView/ │    │
│  │  Vault in     │         │  WebView      │         │  WebView      │    │
│  │  Node.js      │         │               │         │               │    │
│  │               │         │  Vault in     │         │  Vault in     │    │
│  │               │         │  Swift/Kotlin │         │  Swift/Kotlin │    │
│  └───────────────┘         └───────────────┘         └───────────────┘    │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

### Responsive Design: "Feel Different" on Each Device

The web app adapts its presentation - not its data or logic:

| Aspect | Phone | Tablet | Desktop |
|--------|-------|--------|---------|
| Navigation | Bottom tabs, hamburger | Sidebar (collapsible) | Full sidebar |
| Lists | Full-width cards | Grid or list toggle | Dense tables available |
| Input | Large touch targets | Stylus-friendly | Keyboard shortcuts |
| Aperture | Default simpler | User choice | Full detail available |
| External content | Opens in-app browser | Split view option | Secondary BrowserView |

### Mobile Native Shell

Same architecture as Electron, adapted to mobile constraints:

```
iOS (Swift):
├── Native shell (UIKit/SwiftUI)
├── WKWebView for SvelteKit app
├── Vault client in native Swift
│   ├── Keychain integration (native iOS Keychain)
│   ├── CryptoKit for encryption (or libsodium.swift)
│   └── Secure Enclave for key storage (where available)
├── Push notifications (APNs)
└── Share extension (optional)

Android (Kotlin):
├── Native shell (Jetpack Compose or Views)
├── WebView for SvelteKit app
├── Vault client in native Kotlin
│   ├── Android Keystore
│   ├── Tink or libsodium for encryption
│   └── StrongBox (where available)
├── Push notifications (FCM)
└── Share intent handler (optional)
```

### Why Not Just PWA?

PWAs work, but:

| PWA Limitation | Native Shell Solution |
|----------------|----------------------|
| No Keychain access | Native Keychain/Keystore |
| Unreliable offline | Full offline via native storage |
| No background sync | Native background tasks |
| Push requires server key | Native APNs/FCM integration |
| Argon2id may be slow in JS | Native crypto is faster |

### Mobile Build Considerations

- **Code sharing**: Vault client logic can be shared via Rust + FFI (optional)
- **Testing**: Same web app means one e2e suite for web, platform-specific for native
- **Updates**: Web app updates instantly, native shell updates via app stores
- **Accessibility**: iOS VoiceOver and Android TalkBack are mature

### Tablet-Specific UX

Tablets are the sweet spot for many Aristoi users:

- Large enough for complex content
- Touch-friendly (no mouse precision required)
- Portable for support contexts
- Split-view for reference + input

The web app should shine on tablets - not feel like a stretched phone app.

## Tauri Migration (Future Option)

If Tauri's accessibility story improves significantly (consistent screen reader support across platforms), we could consider migration for desktop. The architecture (web app + native vault operations) would transfer cleanly.

## Decision

**Adopt Electron** as the native application shell for Aristoi desktop clients.

Key commitments:

1. Electron v28+ with strict security configuration
2. Context isolation and sandboxed renderers
3. Vault operations in main process only (no Node.js in renderer)
4. Automated accessibility testing in CI
5. Signed/notarized builds for distribution

## References

- [Electron Security Best Practices](https://www.electronjs.org/docs/latest/tutorial/security)
- [1Password Electron Security](https://blog.1password.com/1password-8-the-story-so-far/)
- [electron-forge documentation](https://www.electronforge.io/)
- [libsodium.js](https://github.com/nickelijs/libsodium-wrappers)

---

> **Core Planning Documents:** [Values](../../VALUES.md) ← [Implementation](../../IMPLEMENTATION.md) ← [Plan](../../planning/PROJECT_PLAN.md) ← [Cost](../../COST.md)
