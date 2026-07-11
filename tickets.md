# Tickets: Afterthought MVP

Status: ready-for-agent

These tickets build the Afterthought MVP described in `.scratch/afterthought-mvp/PRD.md`: a local-first SwiftUI macOS app that captures Idea Fragments and uses Supermemory Local to surface Echoes on an Echo Board.

Work the **frontier**: any ticket whose blockers are all done. For a purely linear chain that means top to bottom, except where noted.

## Launch Afterthought with local-first app shell

**What to build:** A runnable native SwiftUI macOS app shell that establishes the local-first foundation: app navigation, Settings, editable Supermemory base URL, connection status, and safe repository hygiene for local Supermemory files.

**Blocked by:** None — can start immediately.

- [ ] The app launches as a native macOS 14+ SwiftUI application.
- [ ] The app presents the primary shell for Projects Sidebar, Project Home area, and Settings.
- [ ] Settings shows Supermemory Local connection status for the configured base URL.
- [ ] The base URL defaults to `http://localhost:6767` and can be edited.
- [ ] Settings can retry the connection status check.
- [ ] The app communicates with Supermemory Local through a raw HTTP boundary rather than a JS/Node bridge.
- [ ] Local Supermemory runtime/secrets are ignored by git.
- [ ] Basic tests or verifications cover connected and disconnected Supermemory status behavior.

## Create Projects and navigate Inbox/Project Home

**What to build:** The user can create and select Projects, open Inbox, and land on Project Home where the main actions for Find Echoes, Fast Capture, and recent activity are visible.

**Blocked by:** Launch Afterthought with local-first app shell.

- [ ] The user can create a Project with a name and optional description.
- [ ] The Projects Sidebar lists Projects and an Inbox collection.
- [ ] Inbox behaves as a collection for projectless Idea Fragments, not as a Project.
- [ ] Selecting a Project shows Project Home for that Project.
- [ ] Selecting Inbox shows projectless captured items or an empty state.
- [ ] Project Home prioritizes the Current Thought input and **Find Echoes** action.
- [ ] Project Home includes the Fast Capture entry point.
- [ ] Project Home includes a recent activity area for future Recent Revivals/Recent Fragments.
- [ ] Local app state is stored in SwiftData.

## Fast Capture non-image Source Artifacts

**What to build:** The user can quickly capture text, links, snippets, article excerpts, social URLs, and video URLs with a mandatory Capture Rationale. Captures become local Idea Fragments and sync searchable memory/metadata into Supermemory Local when available.

**Blocked by:** Create Projects and navigate Inbox/Project Home.

- [ ] Fast Capture feels like a command pad/drop zone rather than a full form.
- [ ] The user can capture Source Types: text, url, snippet, article, social, and video.
- [ ] Capture requires captured material plus Capture Rationale.
- [ ] Empty or generic Capture Rationales such as “interesting”, “cool”, “save”, and “later” are rejected with a helpful nudge.
- [ ] Distilled Idea Fragment is auto-filled from Capture Rationale or source text and remains editable.
- [ ] Thought Type can be selected from Spark, Question, Lead, Direction, and Reference.
- [ ] Project and Topics are optional; Project defaults to the current Project when capturing from Project Home.
- [ ] Captures without a Project appear in Inbox.
- [ ] Each Idea Fragment gets a canonical local fragment ID before Supermemory sync.
- [ ] When Supermemory is connected, captures sync as Afterthought-owned searchable memories with canonical metadata and container tags.
- [ ] When Supermemory is unavailable, captures save locally as Pending Sync.
- [ ] Sync state can become Pending Sync, Synced, or Sync Failed.
- [ ] Tests cover rationale validation, Inbox/default Project behavior, Distilled Idea Fragment auto-fill, and sync state outcomes.

## Screenshot capture and Fragment Detail Sheet

**What to build:** The user can add screenshots as Source Artifacts through drag/drop or clipboard paste, inspect compact previews, open a Fragment Detail Sheet, edit core fields, and re-sync changes when possible.

**Blocked by:** Fast Capture non-image Source Artifacts.

- [ ] Fast Capture accepts screenshot image drag/drop.
- [ ] Fast Capture accepts pasted screenshot image data from the clipboard.
- [ ] Screenshot files are stored locally, with app state referencing the local file.
- [ ] Screenshot recovery relies on Capture Rationale and Distilled Idea Fragment, not OCR.
- [ ] Captured screenshots show compact previews where fragments are listed.
- [ ] Fragment Detail Sheet shows Distilled Idea Fragment, Source Artifact preview, Capture Rationale, source title/URL/platform, Thought Type, Project/Topics, created date, and Revival history placeholder.
- [ ] The user can edit core fields in the detail sheet.
- [ ] Edits update local state and re-sync/update Supermemory when possible.
- [ ] If direct update is unavailable, the app can preserve local correctness and retry or replace memory through the sync boundary.
- [ ] Tests cover screenshot capture, local file reference behavior, editable fields, and sync intent after edits.

## Find Echoes from a Current Thought

**What to build:** The user can enter a Current Thought, start an Echo Board, save the Current Thought as a Session Memory, search Afterthought-owned Supermemory memories across Projects/Inbox, and see initial Echo candidates.

**Blocked by:** Fast Capture non-image Source Artifacts.

- [ ] Project Home provides a Current Thought input with a **Find Echoes** CTA.
- [ ] Submitting a Current Thought creates a Recovery Session for the current Project or context.
- [ ] The submitted Current Thought is saved locally as session history.
- [ ] A Session Memory is added to Supermemory with canonical metadata and container tags.
- [ ] Search query includes Current Thought, Project name/description, and selected Topics when present.
- [ ] Search filters to Afterthought-owned available memories for `user:local` and does not hard-filter by Project.
- [ ] Search retrieves both Idea Fragments and previous Session Memories.
- [ ] Locally Deleted fragments are excluded from results even if Supermemory returns them.
- [ ] Recovery requires an active Supermemory connection and shows a clear disconnected state otherwise.
- [ ] No-results state still saves the Current Thought and shows a calm empty Echo Board.
- [ ] Tests cover search scope, Session Memory creation, disconnected behavior, and no-results behavior.

## Apply Revival Score and Echo presentation rules

**What to build:** Search results are reranked into Echoes using the agreed Revival Score formula, confidence labels, deterministic explanations, weak-match fallback, and distinct presentation types for Idea Fragments and Previous Sessions.

**Blocked by:** Find Echoes from a Current Thought.

- [ ] Revival Score combines semantic match, Unfinishedness, Project relevance, Forgottenness, and Revival Feedback using the agreed initial weights.
- [ ] Thought Type maps to Unfinishedness values for Spark, Question, Direction, Lead, and Reference.
- [ ] Forgottenness buckets are applied based on days since last Revival or creation.
- [ ] Project relevance boosts same Project, previous Session in same Project, same Topic overlap, and Inbox appropriately without hard-filtering cross-Project matches.
- [ ] Revival Feedback boosts prior Revivals and penalizes Not Now in the same Project/current session.
- [ ] Candidates above the threshold are preferred; if fewer than three qualify, weaker matches can appear farther/fainter.
- [ ] Only the top five Echoes are selected for the default Echo Board.
- [ ] Previous Session cards are visually typed separately and do not dominate the board.
- [ ] Echoes receive Strong Echo, Possible Echo, or Faint Echo confidence labels.
- [ ] Explanations are deterministic and use Capture Rationale plus shared Project/Topic/source overlap.
- [ ] Tests cover ranking formula, threshold fallback, confidence labels, Previous Session handling, and explanation generation.

## Render the Guided Canvas Echo Board

**What to build:** The Echo Board visually presents the Current Thought at the center and the top Echoes around it on a controlled Guided Canvas with deterministic radial layout, sparse Candidate Connections, compact source previews, and pan/zoom/select behavior.

**Blocked by:** Apply Revival Score and Echo presentation rules.

- [ ] Current Thought Card appears at the center of the Echo Board.
- [ ] Top five Echoes render in a deterministic radial/ring layout.
- [ ] Stronger Echoes appear closer/brighter and with stronger Candidate Connections.
- [ ] Candidate Connections are sparse and represent contextual reinforcement.
- [ ] Idea Fragment Candidate Cards show Distilled Idea Fragment, Thought Type, Source Type, Capture Rationale preview, explanation, confidence label, and compact source preview.
- [ ] Previous Session Candidate Cards use a distinct style from Idea Fragment cards.
- [ ] The user can pan, zoom, and select cards.
- [ ] Manual card dragging is not available in the MVP.
- [ ] Numeric Revival Score is hidden from the main UI.
- [ ] Selecting an Idea Fragment Echo can open the Fragment Detail Sheet.
- [ ] Tests cover deterministic layout output, card typing, confidence presentation state, and selection behavior.

## Handle Revive, Not Now, and Forget

**What to build:** The user can act on Echoes: Revive useful Echoes into the current Project/session, choose Not Now for project-scoped feedback, and Forget Idea Fragments with local tombstone behavior plus Supermemory delete retry.

**Blocked by:** Render the Guided Canvas Echo Board.

- [ ] Idea Fragment Echoes expose **Revive**, **Not Now**, and **Forget** actions.
- [ ] Previous Session Echoes expose **Revive** and **Not Now** only.
- [ ] Revive creates a reusable Revival record linked to the Recovery Session, Project, candidate, and timestamp.
- [ ] The same Idea Fragment can be revived multiple times across different contexts.
- [ ] Revived Echoes become visibly marked in presentation state.
- [ ] Project Home Recent Revivals updates after Revive.
- [ ] Session Memory context includes revived fragment context after Revive.
- [ ] Not Now hides the Echo immediately in the current session.
- [ ] Not Now is stored as local project/session-scoped Revival Feedback, not global suppression.
- [ ] Forget confirms destructive removal for Idea Fragments.
- [ ] Forget marks the local fragment Deleted immediately and prevents future recovery.
- [ ] Forget calls or queues Supermemory deletion and retries if needed.
- [ ] Tests cover all three actions, reusable Revival records, scoped Not Now feedback, and Deleted tombstone filtering.

## Animate Thread Revival

**What to build:** Revive triggers Afterthought’s signature Thread Revival choreography so that an old Echo feels visually pulled into the Current Thought and active Project context.

**Blocked by:** Handle Revive, Not Now, and Forget.

- [ ] Revive causes the card to lift with scale, shadow, or glow.
- [ ] The Candidate Connection to Current Thought brightens or draws during the action.
- [ ] A lightweight particle transfer travels along the connection line toward the Current Thought.
- [ ] The card spring-snaps into an inner revived orbit.
- [ ] The card shows a **Revived** pill after the action.
- [ ] The Current Thought card subtly pulses.
- [ ] A toast says “Thread revived into this project.”
- [ ] The animation is bounded to the Revive interaction and does not introduce a full physics engine or constant background animation.
- [ ] Tests or preview verifications cover final presentation state after animation completes.

## Load and clear isolated demo memories

**What to build:** Settings can load a reliable `Supermemory Hackathon Demo` Project with seed Idea Fragments and Session Memories tagged as demo data, and can safely clear only demo-tagged data.

**Blocked by:** Apply Revival Score and Echo presentation rules.

- [ ] Settings includes a **Load Demo Memories** action.
- [ ] Loading demo data creates or reuses a dedicated `Supermemory Hackathon Demo` Project.
- [ ] Demo fragments include the agreed Spark, Question, Direction, Lead, Reference, and older Previous Session examples.
- [ ] Demo data is tagged with `demo=true` locally and in Supermemory metadata/container tags.
- [ ] Demo data includes realistic Created dates to exercise Forgottenness.
- [ ] Demo data is searchable through the same Supermemory path as normal captures.
- [ ] Settings includes a **Clear Demo Memories** action.
- [ ] Clear Demo Memories deletes or tombstones only demo-tagged local/Supermemory records.
- [ ] Clear Demo Memories does not affect non-demo Projects, Idea Fragments, Session Memories, Revivals, or screenshots.
- [ ] Tests cover demo load idempotency and safe demo clearing.

## Harden the hackathon demo path

**What to build:** The complete hackathon demo flow is reliable and polished: pre-seed demo data, live-capture one fragment, Find Echoes from a Current Thought, Revive one Echo with Thread Revival, show Recent Revival, and expose enough Supermemory proof/status/debug information for judges.

**Blocked by:** Animate Thread Revival; Load and clear isolated demo memories.

- [ ] The demo Project can be loaded from Settings and produces strong Echoes for the planned Current Thought.
- [ ] A live-captured fragment can be added during the demo without breaking the prepared dataset.
- [ ] The planned Current Thought reliably surfaces five visually useful Echoes.
- [ ] Reviving one Echo updates the Echo Board and Project Home Recent Revivals.
- [ ] Supermemory Local status is visible in Settings.
- [ ] A small proof/debug area can show memory ID, container tags, or metadata for a selected fragment without cluttering the main UI.
- [ ] Offline and no-results states are graceful enough not to derail the demo.
- [ ] Local-first privacy copy is visible in Settings.
- [ ] The app does not require cloud accounts or external LLM calls for the demo.
- [ ] A final manual demo script verification passes from fresh demo seed through Thread Revival.
