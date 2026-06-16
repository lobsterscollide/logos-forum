# logos-forum

A decentralised forum UI module built on the [Logos](https://logos.co) stack. Loads in Basecamp as a `ui_qml` module — post list, topic subscriptions, and a composer wired to a C++ backend over QtRemoteObjects IPC.

The backend is currently a local stub (posts are delivered in-process). The next layer — a Forum Comms module that wraps `logos-delivery` for real peer-to-peer delivery — is the intended next step.

For a minimal scaffold showing just the module structure without application logic, see [logos-forum-minimal](https://github.com/lobsterscollide/logos-forum-minimal).

## What works

- Subscribe to topics (stored as a list, displayed in the sidebar)
- Publish posts to a topic (appear in the post list immediately, local only)
- Unsubscribe from topics
- Identity field wired to the backend (shows "not yet assigned" until the Comms module sets it from a logos-delivery identity)
- Connection status indicator (green when backend replica is ready)

## What's stubbed

- `publishPost` stores locally — no delivery to network peers yet
- `identity` is always empty — needs Forum Comms to assign it from logos-delivery
- No persistence — posts live only in memory (V1 design: ephemeral, real-time delivery)

## Architecture

A full decentralised forum on Logos is three modules talking over IPC:

```
Forum UI  (this repo — QML + C++ backend)
    ↓ QtRemoteObjects IPC
Forum App Backend  (C++ core module, owns post state)
    ↓ QtRemoteObjects IPC
Forum Comms  (C++ module wrapping logos-delivery)
    ↓
logos-delivery  (already ships in Basecamp)
    ↓ Network
```

V1 is ephemeral — posts delivered in real-time to subscribers, no storage.
V2 adds logos-storage for history and offline catch-up.

## IPC interface (forum.rep)

```
class Forum
{
    SLOT(void publishPost(QString topic, QString content))
    SLOT(void subscribeTopic(QString topic))
    SLOT(void unsubscribeTopic(QString topic))

    PROP(QVariantList posts READONLY)
    PROP(QStringList subscribedTopics READONLY)
    PROP(QString identity READONLY)
    PROP(QString status="Connecting..." READONLY)
}
```

## Building

Requires [logos-module-builder](https://github.com/logos-co/logos-module-builder) and Nix with flakes enabled.

```bash
nix build
```

Output is `result/` — a `.lgx` file loadable in Basecamp.

## Loading in Basecamp

1. Open Basecamp
2. Go to Settings → Modules → Load from file
3. Select `result/logos-forum-module.lgx`

## Structure

```
logos-forum/
├── flake.nix               # Nix build
├── metadata.json           # Module manifest
├── CMakeLists.txt          # CMake — uses LogosModule.cmake
└── src/
    ├── forum.rep           # QtRemoteObjects interface
    ├── forum_backend.h     # C++ backend declaration
    ├── forum_backend.cpp   # C++ backend (stub — local delivery only)
    └── qml/
        └── Main.qml        # QML view — post list, composer, topics sidebar
```

## References

- [logos-module-builder](https://github.com/logos-co/logos-module-builder) — template and CMake tooling
- [forum-sample-app](https://github.com/logos-co/forum-sample-app) — Logos' reference architecture
- [logos-playground](https://github.com/jzaki/logos-playground) — zero-to-Logos guides
- [logos-docs / messaging](https://github.com/logos-co/logos-docs/tree/main/docs/messaging) — Delivery module API
