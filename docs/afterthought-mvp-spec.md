# Afterthought MVP Spec

**Tagline:** Your unfinished ideas, revived when they matter.

**Pitch:** Afterthought is a local-first macOS app that captures rough ideas, saved inspiration, and unfinished thought fragments, then uses Supermemory Local to revive the most relevant ones when you start thinking about a new project.

## Primary User

Afterthought is for an **Active Ideator**: a builder, designer, student, researcher, or creator who constantly saves inspiration and rough thoughts, then later forgets why those things mattered.

## Core Loop

1. User captures a thought, link, snippet, article excerpt, or screenshot.
2. User adds a mandatory rationale: “Why is this worth remembering?”
3. App saves the captured material locally and syncs searchable text/metadata into Supermemory Local.
4. Later, user starts from a Current Thought and clicks **Find Echoes**.
5. App searches Afterthought-owned Supermemory memories, reranks them, and shows the top Echoes on an Echo Board.
6. User clicks **Revive** to pull a useful old thought into the current project/session.

## MVP Scope

### Required capture types

- Text
- Screenshot via drag/drop or clipboard paste
- Pasted links
- Pasted snippets
- Manual article URL/excerpt capture
- Social/video URLs as URL/screenshot/snippet + rationale

### Explicitly not MVP

- Voice transcription
- OCR
- Browser extension
- Instagram/Twitter/YouTube scraping or embeds
- Custom screenshot tool
- Background monitoring
- Cloud accounts
- Required external LLM
- Full graph/whiteboard editor

## Product Objects

```txt
Project
  └── Recovery Session / Echo Board
        ├── Current Thought
        ├── Revival Candidates / Echoes
        └── Revivals
```

- **Project:** lightweight workspace, more than a folder, less than a full document workspace.
- **Inbox:** collection for captures without a project; not a project.
- **Current Thought:** what the user is thinking about now.
- **Echo Board:** user-facing recovery canvas for a Recovery Session.
- **Echo:** user-facing Revival Candidate.
- **Revival:** record that an Idea Fragment was reused in a session/project.

## Fast Capture UX

Fast Capture should feel like a command pad/drop zone, not a database form.

Required:

- Captured material
- Capture Rationale

Auto-filled/editable:

- Distilled Idea Fragment
- Thought Type
- Project
- Topics

Optional:

- Source title
- Source URL/platform

Validation:

- Capture Rationale is mandatory.
- Reject empty/generic rationales like “interesting”, “cool”, “save”, “later”.
- Minimum useful rationale length: roughly 12–15 characters.

## Thought Types

| Thought Type | Meaning | Unfinishedness |
| --- | --- | ---: |
| Spark | Raw promising idea | 1.00 |
| Question | Unresolved doubt/question | 0.95 |
| Direction | Concrete possible path | 0.80 |
| Lead | External inspiration/clue | 0.65 |
| Reference | Mostly polished reference material | 0.30 |

## Source Types

- `text`
- `screenshot`
- `url`
- `snippet`
- `article`
- `social`
- `video`

Optional platform metadata can hold values like `instagram`, `x`, `youtube`, or `web`.

## Echo Board UX

- Current Thought card appears at the center.
- Top 5 Echoes appear around it in a deterministic radial/ring layout.
- Stronger Echoes appear closer/brighter with thicker lines.
- Candidate links are sparse and mean contextual reinforcement, not generic graph similarity.
- Users can pan/zoom/select; no manual card dragging in MVP.
- Numeric Revival Score is hidden from main UI.

Confidence labels:

- Strong Echo
- Possible Echo
- Faint Echo

Card types:

1. Current Thought Card
2. Idea Fragment Candidate Card
3. Previous Session Candidate Card
4. Revived Fragment Card

Previous Session cards have only **Revive** and **Not Now**. Idea Fragment cards have **Revive**, **Not Now**, and **Forget**.

## Revival Actions

User-facing actions:

- **Revive**: incorporate this Echo into the current project/session.
- **Not Now**: hide/penalize for this project/session only.
- **Forget**: delete the fragment from app memory.

Internal/domain meanings:

- Incorporate = Revive
- Dismiss = Not Now
- Delete = Forget

## Thread Revival Animation

When user clicks **Revive**:

1. Card lifts with scale/shadow/glow.
2. Connection line draws or brightens between Current Thought and card.
3. 8–15 lightweight particles travel along the line toward the Current Thought.
4. Card spring-snaps into an inner revived orbit.
5. Card shows a **Revived** pill.
6. Current Thought card subtly pulses.
7. Toast: “Thread revived into this project.”

No full physics engine or constant background animation.

## Ranking

Initial Revival Score:

```txt
0.50 semantic_match
0.20 unfinishedness
0.15 project_relevance
0.10 forgottenness
0.05 revival_feedback
```

Forgottenness buckets:

| Age since last revival/creation | Forgottenness |
| --- | ---: |
| 0–2 days | 0.10 |
| 3–7 days | 0.30 |
| 8–21 days | 0.60 |
| 22–60 days | 0.85 |
| 60+ days | 1.00 |

Project relevance:

| Scope | Score |
| --- | ---: |
| Same project | 1.00 |
| Previous session same project | 0.90 |
| Same topic/tag overlap | 0.70 |
| No project / Inbox | 0.50 |
| Different project | 0.35 |

Revival feedback:

| Prior feedback | Score |
| --- | ---: |
| Previously revived in same project | 1.00 |
| Previously revived elsewhere | 0.70 |
| No prior feedback | 0.50 |
| Not Now in same project | 0.15 |
| Not Now in current session | 0.00 |

Search threshold:

- Prefer candidates above `0.45`.
- If fewer than 3 candidates, show best available as weaker/fainter matches.
- Never show locally Deleted fragments or current-session Not Now items.

## Non-LLM Explanations

MVP does not require an external LLM.

Explanation template:

```txt
This may matter now because your current thought and this fragment both point toward “{shared_topic_or_phrase}.”
You originally saved it because: “{capture_rationale}.”
```

Same-project variant:

```txt
This came from the same project and shares the theme “{topic}.”
```

Cross-project variant:

```txt
This came from another project, but shares the theme “{topic}.”
```

## Supermemory + Local Storage Split

Supermemory Local stores searchable memory:

- Distilled Idea Fragment
- Capture Rationale
- source text/snippet/title/url
- Thought Type
- Project ID/name
- topics/tags
- status metadata
- timestamps
- Session Memories

SwiftData stores app/product state:

- Projects
- Recovery Sessions
- screenshot file paths
- canvas/UI state if needed
- user actions: Revive / Not Now / Forget
- mappings between local IDs and Supermemory memory IDs

Canonical identity:

- App-generated `fragmentId` is canonical.
- Supermemory `memoryId` is an external mapping.

## Supermemory Metadata

Canonical metadata keys:

```json
{
  "kind": "idea_fragment|session_memory",
  "fragment_id": "uuid-or-null",
  "session_id": "uuid-or-null",
  "project_id": "uuid-or-null",
  "project_name": "string-or-null",
  "thought_type": "spark|question|lead|direction|reference|null",
  "source_type": "text|screenshot|url|snippet|article|social|video|null",
  "platform": "string-or-null",
  "status": "available|deleted",
  "demo": "true|false",
  "created_at": "iso-date",
  "updated_at": "iso-date"
}
```

Container tags:

```txt
user:local
afterthought
project:{projectId}
inbox
demo
```

Search filters:

- `user:local`
- `afterthought`
- `kind in [idea_fragment, session_memory]`
- `status=available`
- no hard project filter

Afterthought searches only Afterthought-owned memories in MVP.

## Sync + Offline Behavior

Supermemory Local is expected to run separately at default base URL:

```txt
http://localhost:6767
```

The base URL is editable in Settings.

Sync states:

- Pending Sync
- Synced
- Sync Failed

If Supermemory is offline:

- Capture still saves locally as Pending Sync.
- Recovery requires Supermemory connection.
- Pending sync retries on reconnect/manual retry.

Forget behavior:

- Mark local fragment as Deleted immediately.
- Hide/filter locally.
- Queue Supermemory deletion retry if delete fails.

## Screens

1. Projects Sidebar
2. Project Home
3. Echo Board
4. Fragment Detail Sheet
5. Local Settings

Project Home priorities:

1. Start Recovery Session / Find Echoes
2. Fast Capture
3. Recent Revivals / Recent Fragments

Settings includes:

- Supermemory Local status
- editable base URL
- sync status
- demo seed controls
- privacy note

## Demo Story

Persona: a builder/designer constantly saving internet inspiration and rough project ideas.

Demo arc:

1. Pre-seed most demo fragments.
2. Live-capture one thought.
3. Open/create `Supermemory Hackathon Demo` project.
4. Enter Current Thought: “I want to build a local memory tool that helps people recover half-baked ideas from saved inspiration.”
5. Click **Find Echoes**.
6. Echo Board surfaces 5 Echoes.
7. Click **Revive** on one.
8. Thread Revival animation pulls it into the current thought.
9. Project Home shows Recent Revival.

Seed data is isolated with `demo=true` and a dedicated demo project.

## Privacy Claim

Afterthought stores fragments, screenshots, and recovery history on the Mac. Search runs through Supermemory Local at `localhost:6767`. The MVP has no cloud accounts and no required external LLM calls.
