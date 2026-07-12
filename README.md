# Afterthought

[![macOS](https://img.shields.io/badge/macOS-14.0+-black.svg)](#requirements)
[![Swift](https://img.shields.io/badge/Swift-5.9+-orange.svg)](Package.swift)
[![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-blue.svg)](Sources/Afterthought)
[![Local First](https://img.shields.io/badge/local--first-yes-green.svg)](#local-first-by-design)
[![Supermemory](https://img.shields.io/badge/search-Supermemory%20Local-purple.svg)](#supermemory-local)

Afterthought is a local-first macOS app for capturing unfinished ideas, screenshots, links, snippets, and half-formed thoughts — then resurfacing them later as visual **Echoes** when they become relevant again.

It is built for builders, designers, students, researchers, and creators who constantly save inspiration but later forget *why* it mattered. Instead of becoming another notes app or bookmark pile, Afterthought stores the context behind the capture and uses Supermemory Local to revive the right fragments at the right moment.

> Your unfinished ideas, revived when they matter.

---

## Demo

> Add the final hackathon demo video here.

<p align="center">
  <a href="https://github.com/YOUR_USERNAME/YOUR_REPO/assets/demo.mp4">
    <img src="docs/media/demo-cover.png" alt="Afterthought demo video cover" width="900" />
  </a>
</p>

**Suggested demo recording:**

```text
1. Load demo memories from Settings.
2. Open the Supermemory Hackathon Demo project.
3. Capture a screenshot or YouTube URL through Fast Capture.
4. Enter a Current Thought.
5. Open the Echo Board.
6. Show screenshot cards, YouTube thumbnails, and connection lines.
7. Revive one Echo into the current session.
```

---

## Screenshots

> Replace these placeholders with real screenshots before publishing.

### Project home

<p align="center">
  <img src="docs/media/project-home.png" alt="Afterthought project home" width="900" />
</p>

### Fast Capture

<p align="center">
  <img src="docs/media/fast-capture.png" alt="Afterthought Fast Capture" width="720" />
</p>

### Echo Board with screenshots and YouTube references

<p align="center">
  <img src="docs/media/echo-board.png" alt="Afterthought Echo Board" width="900" />
</p>

### Settings and demo loader

<p align="center">
  <img src="docs/media/settings.png" alt="Afterthought Settings" width="720" />
</p>

---

## What it does

Afterthought has three core loops:

1. **Capture** rough inspiration before it disappears.
2. **Explain** why it is worth remembering.
3. **Recover** relevant fragments later through the Echo Board.

### Fast Capture

Capture anything that may become useful later:

| Capture type | Support |
|---|---|
| Plain text | Type or paste a thought |
| Links | Paste or drop URLs |
| YouTube videos | Save the URL and render a thumbnail on the Echo Board |
| Screenshots | Drop or paste an image; stored locally and shown later |
| Snippets | Save rough notes, quotes, code, or article excerpts |
| Source context | Store title, URL, source text, and rationale metadata |

Every capture requires a **Capture Rationale** — the reason this fragment mattered at the moment of saving. This is the difference between Afterthought and a bookmark manager.

### Echo Board

The Echo Board is the visual recovery canvas. You enter a **Current Thought**, and Afterthought searches your saved fragments for related older thinking.

Echoes can include:

- screenshot cards
- YouTube thumbnail cards
- local idea fragments
- previous inspiration from the same project
- relevant fragments from other projects or Inbox

Connections are visualized as lines:

| Link type | Visual treatment |
|---|---|
| Strong / possible match | Solid line |
| Weak match | Dotted line |
| Revived match | Green revived state |

Echo cards use traffic-light style actions:

| Button | Action |
|---|---|
| Red | Not Now |
| Yellow | Details |
| Green | Revive |

### Thread Revival

When an Echo is useful, revive it into the current session. Afterthought records that the older fragment became relevant again, creating a lightweight memory trail between past inspiration and present work.

### Demo data

Settings includes a hackathon demo loader that seeds:

- a `Supermemory Hackathon Demo` project
- screenshot-backed fragments
- YouTube-backed fragments
- local-first / memory-tool references
- previous recovery sessions
- demo metadata in Supermemory

This makes it easy to run a polished demo without manually creating data.

---

## Why Afterthought exists

Most knowledge tools optimize for finished notes, polished documents, or searchable archives. But creative work often starts somewhere messier:

- a screenshot you took without naming it
- a YouTube video that sparked a product idea
- a half-written question
- a design detail you wanted to revisit
- a bookmark that only mattered because of what you were thinking that day

The problem is not just storage. The problem is **future relevance**.

Afterthought treats unfinished thinking as first-class product data. It stores both the source artifact and the user's reason for saving it, then uses semantic search to revive the fragment when a new Current Thought makes it useful again.

---

## Core vocabulary

Afterthought uses a deliberate domain language:

| Term | Meaning |
|---|---|
| **Idea Fragment** | A rough, incomplete unit of thinking saved for possible future use |
| **Capture Rationale** | Why the fragment mattered when it was captured |
| **Distilled Idea Fragment** | A short retrievable version of the captured thought |
| **Current Thought** | What the user is thinking about right now |
| **Recovery Session** | The deliberate act of comparing a Current Thought against older fragments |
| **Echo Board** | The visual canvas where relevant older fragments are shown as Echoes |
| **Echo** | A resurfaced fragment that may be relevant now |
| **Revive** | Accept an Echo into the current project/session |
| **Not Now** | Dismiss an Echo for the current session without deleting it |
| **Forget** | Permanently remove a fragment from memory |

---

## Features

### Capture workflow

- Fast Capture sheet for low-friction saving
- Drag/drop or paste screenshots
- Paste or drop URLs
- YouTube URL detection
- Local screenshot persistence
- Capture Rationale validation
- Auto-filled distilled idea fragment
- Thought type selection: Spark, Question, Direction, Lead, Reference
- Project-aware or Inbox capture
- Local-first SwiftData persistence
- Best-effort Supermemory sync

### Recovery workflow

- Current Thought entry per project
- Recovery Session creation
- Supermemory-powered semantic search
- Local fallback search when Supermemory is unavailable
- Relevance scoring with semantic match, project scope, thought type, and forgottenness
- Echo Board canvas with pan/zoom
- Screenshot and YouTube visual artifact cards
- Solid and dotted relationship lines
- Revive / Details / Not Now actions
- Previous session history

### Supermemory integration

- Raw HTTP client boundary
- Configurable base URL
- Health check in Settings
- Document creation with metadata
- Search scoped to Afterthought container tags
- Supermemory IDs stored locally
- Demo memories synced with canonical metadata

### Local-first behavior

- SwiftData is the source of truth for app state
- Screenshots are stored locally in Application Support
- Supermemory stores searchable retrieval data
- If Supermemory is offline, captures still save locally
- Sync state tracks pending, synced, and failed records

### Demo support

- Load demo memories
- Clear demo memories
- Seed screenshot fragments
- Seed YouTube fragments with thumbnail URLs
- Seed project and inbox fragments
- Seed previous recovery sessions
- Show Supermemory status for judges

---

## Keyboard shortcuts

| Shortcut | Action |
|---|---|
| `⌘N` | Open Fast Capture |
| `⌘,` | Open Settings |
| `Return` | Find Echoes from the Current Thought field |
| `⌘Return` | Save Fast Capture |
| `Esc` | Close Fast Capture or Echo Board |
| `⌘0` | Reset Echo Board canvas layout |

---

## Install

Afterthought is currently intended to be built from source.

### Requirements

- macOS 14.0+
- Xcode 15+
- Swift 5.9+
- Supermemory Local for semantic search

### Build and run

```bash
git clone https://github.com/YOUR_USERNAME/Afterthought.git
cd Afterthought
swift run Afterthought
```

### Run tests

```bash
swift test
```

### Build only

```bash
swift build
```

---

## Supermemory Local

Afterthought expects Supermemory Local to be running separately. The default URL is:

```text
http://localhost:6767
```

You can change this in Settings.

### Health check

```bash
curl http://localhost:6767/v3/health
```

Expected response:

```json
{"status":"ok"}
```

### Provider key

Supermemory may require a provider key for indexing. For example:

```bash
export GROQ_API_KEY="..."
export SUPERMEMORY_DATA_DIR="$PWD/.supermemory"
/Users/$USER/.supermemory/bin/supermemory-server
```

Afterthought communicates with Supermemory through raw HTTP endpoints such as:

| Endpoint | Purpose |
|---|---|
| `GET /v3/health` | Connection status |
| `POST /v3/documents` | Add searchable memory |
| `POST /v3/search` | Retrieve relevant Echo candidates |
| `DELETE /v3/documents/:id` | Remove synced memory |

Search is scoped using Supermemory container tags:

```json
{
  "q": "current thought",
  "containerTags": ["afterthought"],
  "limit": 20
}
```

---

## Usage

### 1. Start Supermemory Local

Start Supermemory before launching the app if you want semantic search.

```bash
SUPERMEMORY_DATA_DIR="$PWD/.supermemory" supermemory-server
```

### 2. Launch Afterthought

```bash
swift run Afterthought
```

### 3. Load demo data

Open Settings and click **Load Demo Memories**.

This creates:

- demo projects
- screenshot fragments
- YouTube video fragments
- previous sessions
- Supermemory-searchable memories

### 4. Find Echoes

Open the demo project and try:

```text
Show me my screenshot captures and YouTube references about local-first memory tools.
```

### 5. Use the Echo Board

- Drag the canvas to pan
- Pinch to zoom
- Drag Echo cards around
- Click red to dismiss
- Click yellow for details
- Click green to revive
- Press `⌘0` to reset layout

---

## Project structure

```text
Afterthought/
├── Package.swift
├── CONTEXT.md
├── Sources/
│   ├── Afterthought/
│   │   ├── AfterthoughtApp.swift
│   │   ├── ContentView.swift
│   │   └── Views/
│   │       ├── SidebarView.swift
│   │       ├── ProjectHomeView.swift
│   │       ├── FastCaptureView.swift
│   │       ├── EchoBoardView.swift
│   │       └── SettingsView.swift
│   └── AfterthoughtCore/
│       ├── Models/
│       │   ├── IdeaFragment.swift
│       │   ├── Project.swift
│       │   ├── RecoverySession.swift
│       │   ├── Revival.swift
│       │   ├── ThoughtType.swift
│       │   └── SourceType.swift
│       └── Services/
│           ├── CaptureService.swift
│           ├── DemoSeedService.swift
│           ├── RevivalScoreService.swift
│           └── SupermemoryClient.swift
├── Tests/
│   └── AfterthoughtCoreTests/
├── docs/
│   ├── afterthought-mvp-spec.md
│   └── adr/
└── tickets.md
```

---

## Architecture

Afterthought is a native SwiftUI macOS app with a local-first architecture.

| Layer | Responsibility |
|---|---|
| SwiftUI views | App shell, capture flow, Echo Board, settings |
| SwiftData models | Projects, fragments, sessions, revivals, sync state |
| AfterthoughtCore services | Capture validation, scoring, demo seeding, Supermemory client |
| Supermemory Local | Semantic retrieval and searchable memory indexing |
| Local filesystem | Screenshot artifact storage |

### Storage split

Afterthought intentionally splits product state from retrieval state:

| Stored locally in SwiftData | Stored/searchable in Supermemory |
|---|---|
| Projects | Distilled idea text |
| Recovery sessions | Capture rationale |
| Revivals | Source text |
| Screenshot paths | Thought type metadata |
| Sync state | Project metadata |
| Supermemory IDs | Source URL and media metadata |

This keeps native app state reliable while using Supermemory for retrieval-oriented memory search.

### Scoring

Echo ranking uses several signals:

- semantic match from Supermemory
- local keyword match fallback
- thought type unfinishedness
- project relevance scope
- forgottenness / age
- previous revival feedback

The goal is not to show every related note. The goal is to revive fragments that may actually matter now.

---

## Local-first by design

Afterthought is built around local ownership:

- no required cloud account
- no telemetry
- local SwiftData app state
- local screenshot files
- local Supermemory runtime
- semantic search through local Supermemory
- graceful degraded behavior when Supermemory is offline

Supermemory can use model provider keys for indexing, but Afterthought itself is not designed around a hosted account or cloud-first workflow.

---

## Development

### Common commands

| Command | What it does |
|---|---|
| `swift run Afterthought` | Build and launch the app |
| `swift build` | Compile the package |
| `swift test` | Run the test suite |
| `swift package clean` | Remove SwiftPM build artifacts |

### Test coverage

The test suite covers:

- model defaults and relationships
- capture rationale validation
- auto-filled distilled fragments
- revival scoring
- Supermemory client request/response behavior
- demo seed coverage
- source type coverage
- effective search result content handling

---

## Roadmap

Potential next steps:

- richer screenshot OCR and text extraction
- direct YouTube metadata/title fetching
- persistent Echo Board card positions per session
- project-scoped Not Now feedback
- true Forget / tombstone sync retry queue
- better shader/texture asset pipeline for visual cards
- packaging as a signed macOS app
- menu bar quick capture
- global keyboard shortcut capture
- import from browser history or bookmarks

---

## Contributing

Contributions are welcome. Good starting points:

- improve Echo Board layout and animation polish
- add tests for UI-adjacent data transformations
- improve Supermemory readiness diagnostics
- add packaging scripts
- add real screenshot/video demo assets
- improve README media and onboarding docs

Before opening a PR:

```bash
swift test
```

Please keep the domain language consistent with `CONTEXT.md`.

---

## License

License has not been finalized yet. Add a `LICENSE` file before public distribution.

---

## Acknowledgements

Afterthought is built with:

- SwiftUI
- SwiftData
- AppKit
- Supermemory Local
- Swift Testing

It is inspired by the messy, human side of creative work: the half-saved thought, the screenshot with no filename, the link you knew mattered, and the future moment when it finally does.
