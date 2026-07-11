# Afterthought MVP

Status: ready-for-agent

## Problem Statement

Active Ideators constantly capture rough ideas, screenshots, snippets, articles, social posts, video links, and half-formed project directions, but they often forget why those Source Artifacts mattered. Existing bookmarking, notes, and social-save flows preserve the artifact but lose the Capture Rationale, so saved inspiration becomes a graveyard of contextless material.

When an Active Ideator starts a new Project or Current Thought, they need their past unfinished thinking to reappear at the right moment. They do not need another generic notes app, search page, or chatbot. They need Afterthought: a local-first recovery engine that revives old Idea Fragments as Echoes when they become relevant again.

## Solution

Build Afterthought as a native SwiftUI macOS 14+ app for a single local user. The MVP lets an Active Ideator use Fast Capture to save captured material plus a mandatory Capture Rationale, stores searchable memory in Supermemory Local, stores app/product state in SwiftData, and provides an Echo Board where a Current Thought is surrounded by the top relevant Echoes.

The main product loop is:

1. The user captures a thought, link, snippet, article excerpt, social/video URL, or screenshot.
2. The user answers “Why is this worth remembering?”
3. The app stores the Idea Fragment locally and syncs searchable text/metadata to Supermemory Local.
4. Later, inside a Project, the user enters a Current Thought and clicks **Find Echoes**.
5. The app searches Afterthought-owned memories from Supermemory Local, reranks them with a Revival Score, and renders the top Echoes on a Guided Canvas.
6. The user clicks **Revive** to perform a Thread Revival, creating a Revival record and visually pulling the Echo into the active project context.

The MVP emphasizes a polished local-first Mac experience, strong demo clarity, and meaningful use of Supermemory Local without requiring cloud accounts, platform scraping, OCR, voice transcription, browser extensions, background monitoring, or an external LLM.

## User Stories

1. As an Active Ideator, I want to capture a rough text thought quickly, so that I do not lose it before it becomes useful.
2. As an Active Ideator, I want to paste a link into Fast Capture, so that internet inspiration can become part of my recoverable memory.
3. As an Active Ideator, I want to paste a snippet into Fast Capture, so that an excerpt can be remembered with my own context.
4. As an Active Ideator, I want to save an article URL or excerpt manually, so that useful reading material can become a Source Artifact without requiring article scraping.
5. As an Active Ideator, I want to save social or video URLs as simple Source Artifacts, so that tweets, reels, posts, and videos can be remembered without platform integrations.
6. As an Active Ideator, I want to drag and drop a screenshot into Fast Capture, so that visual inspiration can be saved.
7. As an Active Ideator, I want to paste a screenshot from the clipboard, so that macOS screenshot workflows remain fast.
8. As an Active Ideator, I want every capture to ask “Why is this worth remembering?”, so that Future Me knows why I saved it.
9. As an Active Ideator, I want Afterthought to reject empty or generic Capture Rationales, so that my memory does not become another bookmark graveyard.
10. As an Active Ideator, I want Capture Rationale validation to be gentle, so that Fast Capture still feels quick.
11. As an Active Ideator, I want Fast Capture to feel like a command pad or drop zone, so that capture does not feel like database entry.
12. As an Active Ideator, I want only captured material and Capture Rationale to be required, so that I can save something in roughly ten seconds.
13. As an Active Ideator, I want Afterthought to auto-fill a Distilled Idea Fragment from my rationale or source text, so that the saved item is retrievable without extra typing.
14. As an Active Ideator, I want to edit the Distilled Idea Fragment, so that the retrievable wording matches what I meant.
15. As an Active Ideator, I want Thought Type to be suggested or editable, so that Afterthought can understand whether something is a Spark, Question, Lead, Direction, or Reference.
16. As an Active Ideator, I want Project and Topics to be optional during capture, so that classification never blocks capture.
17. As an Active Ideator, I want captures without a Project to go to Inbox, so that uncategorized fragments are still saved and searchable.
18. As an Active Ideator, I want Project captures to default to the current Project, so that relevant fragments stay close to active work.
19. As an Active Ideator, I want captured screenshots to be stored locally, so that visual Source Artifacts remain private on my Mac.
20. As an Active Ideator, I want screenshots to be recoverable through the Capture Rationale and Distilled Idea Fragment, so that OCR is not required.
21. As an Active Ideator, I want to create a Project, so that my Current Thoughts, Echo Boards, Idea Fragments, and Revivals can gather around a goal.
22. As an Active Ideator, I want a Project to be more than a folder but less than a full document workspace, so that it remains lightweight.
23. As an Active Ideator, I want Project Home to prioritize entering a Current Thought, so that recovery is the main action.
24. As an Active Ideator, I want Project Home to include Fast Capture, so that saving and recovering thoughts live in the same place.
25. As an Active Ideator, I want Project Home to show recent Revivals and fragments, so that I can see continuity in my thinking.
26. As an Active Ideator, I want to enter a Current Thought, so that Afterthought can search my past thinking for relevant Echoes.
27. As an Active Ideator, I want the Current Thought to be saved as a Session Memory, so that previous discussions can become recoverable later.
28. As an Active Ideator, I want to click **Find Echoes**, so that I can intentionally start an Echo Board.
29. As an Active Ideator, I want recovery to be explicit rather than background monitoring, so that the app stays simple, private, and predictable.
30. As an Active Ideator, I want the Echo Board to show my Current Thought at the center, so that the visual layout starts from what I am thinking now.
31. As an Active Ideator, I want Echoes to appear around the Current Thought, so that old thoughts feel spatially connected to present work.
32. As an Active Ideator, I want the top five Echoes to appear by default, so that the board is rich without becoming cluttered.
33. As an Active Ideator, I want stronger Echoes to appear closer and brighter, so that I can understand relevance without reading a numeric score.
34. As an Active Ideator, I want confidence labels like Strong Echo, Possible Echo, and Faint Echo, so that I can quickly judge resurfaced thoughts.
35. As an Active Ideator, I want sparse Candidate Connections, so that the board shows relationships without becoming a giant graph.
36. As an Active Ideator, I want Candidate Connections to mean contextual reinforcement, so that lines on the board have a precise meaning.
37. As an Active Ideator, I want to pan and zoom the Echo Board, so that the visual recovery experience feels like a canvas.
38. As an Active Ideator, I do not want to manually drag cards in the MVP, so that the Guided Canvas remains controlled and understandable.
39. As an Active Ideator, I want Idea Fragment Candidate Cards to show compact source previews, so that I get context without clutter.
40. As an Active Ideator, I want a screenshot thumbnail, URL title/domain, or snippet preview on cards, so that I recognize the Source Artifact quickly.
41. As an Active Ideator, I want full Source Artifact details in a detail sheet, so that the canvas can stay compact.
42. As an Active Ideator, I want a deterministic “why it matters now” explanation, so that every Echo explains its relevance without requiring an LLM.
43. As an Active Ideator, I want explanations to use Capture Rationale and shared topic/project/source overlap, so that the connection is grounded in my own saved context.
44. As an Active Ideator, I want Afterthought to retrieve both Idea Fragments and previous Session Memories, so that old captures and old discussions can both resurface.
45. As an Active Ideator, I want Previous Session cards to look different from Idea Fragment cards, so that I know whether an Echo is a saved fragment or a past discussion.
46. As an Active Ideator, I want at most one Previous Session card to dominate the top Echoes, so that fragments remain the main recovery object.
47. As an Active Ideator, I want to click **Revive** on a useful Echo, so that it becomes part of my current Project or Recovery Session.
48. As an Active Ideator, I want Revive to create a reusable Revival record, so that the same Idea Fragment can become useful in multiple contexts.
49. As an Active Ideator, I want Thread Revival to animate the old thought into the Current Thought, so that the demo and product feel memorable.
50. As an Active Ideator, I want a Revived pill and stronger connection line after Revive, so that the accepted state is obvious.
51. As an Active Ideator, I want a toast saying “Thread revived into this project,” so that I receive clear feedback after Revive.
52. As an Active Ideator, I want the Current Thought card to pulse during Thread Revival, so that the old thought feels pulled into present work.
53. As an Active Ideator, I want Revived fragments to appear in Project Home, so that useful recoveries remain visible after the Echo Board.
54. As an Active Ideator, I want **Not Now** to hide an Echo in the current session, so that irrelevant results do not distract me.
55. As an Active Ideator, I want Not Now to be project-scoped rather than global, so that the same Idea Fragment can still resurface elsewhere.
56. As an Active Ideator, I want **Forget** to remove an Idea Fragment from app memory, so that I can clean up things that should not exist anymore.
57. As an Active Ideator, I want Forget to confirm destructive deletion, so that I do not accidentally delete useful memory.
58. As an Active Ideator, I want Previous Session cards to omit Forget in the MVP, so that project history deletion is not accidentally exposed.
59. As an Active Ideator, I want deleted fragments to stop appearing in Echo Boards immediately, so that Forget feels reliable even if Supermemory deletion retries later.
60. As an Active Ideator, I want a Fragment Detail Sheet, so that I can inspect and edit a saved Idea Fragment.
61. As an Active Ideator, I want to edit Capture Rationale after saving, so that I can improve bad context later.
62. As an Active Ideator, I want to edit Thought Type, Project, Topics, title, URL, and snippet metadata, so that saved fragments can evolve.
63. As an Active Ideator, I want edits to re-sync to Supermemory Local when possible, so that future recovery uses updated text.
64. As an Active Ideator, I want Afterthought to search across all Afterthought-owned memory rather than only the current Project, so that cross-project ideas can resurface.
65. As an Active Ideator, I want same-Project memories to receive a boost, so that relevant local context is prioritized.
66. As an Active Ideator, I want cross-Project matches to still appear if semantically strong, so that surprising old ideas can become useful.
67. As an Active Ideator, I want Inbox fragments to remain searchable, so that unfiled captures are not lost.
68. As an Active Ideator, I want Revival Score to combine semantic match, Unfinishedness, Project relevance, Forgottenness, and Revival Feedback, so that the app ranks thoughts by revival potential rather than simple recency.
69. As an Active Ideator, I want Spark and Question fragments to rank as more unfinished than References, so that rough thinking is prioritized.
70. As an Active Ideator, I want older unrevisited fragments to receive a Forgottenness boost, so that abandoned thinking can return later.
71. As an Active Ideator, I want recently Not Now fragments to be penalized in the same Project, so that the app learns from my feedback.
72. As an Active Ideator, I want candidates below confidence threshold to appear fainter or farther away, so that weak matches are distinguishable.
73. As an Active Ideator, I want no-results Echo Boards to still save the Current Thought, so that today’s thinking can become tomorrow’s memory.
74. As an Active Ideator, I want no-results state to be calm and helpful, so that the app does not feel broken.
75. As an Active Ideator, I want Capture to work while Supermemory Local is offline, so that I can still save thoughts.
76. As an Active Ideator, I want offline captures to become Pending Sync, so that they sync later when Supermemory reconnects.
77. As an Active Ideator, I want Recovery Sessions to require Supermemory Local, so that Echoes come from the actual memory engine.
78. As an Active Ideator, I want Supermemory connection status in Settings, so that I know whether local memory is available.
79. As an Active Ideator, I want the base URL to default to `http://localhost:6767`, so that the standard Supermemory Local setup works immediately.
80. As an Active Ideator, I want the base URL to be editable, so that custom local ports can be used.
81. As an Active Ideator, I want pending and failed sync counts in Settings, so that I understand whether memory sync is healthy.
82. As an Active Ideator, I want retry controls for failed syncs, so that I can recover from local API failures.
83. As an Active Ideator, I want Afterthought to clearly say that captures and screenshots stay on my Mac, so that I trust it with messy unfinished thinking.
84. As an Active Ideator, I want no cloud account requirement, so that the MVP feels local-first.
85. As a hackathon judge, I want to see Supermemory Local connection status, so that I can verify meaningful local Supermemory usage.
86. As a hackathon judge, I want to see Echoes come from semantic memory search, so that the product is more than a local database UI.
87. As a hackathon judge, I want metadata and container-tag usage to be visible in a debug/status area, so that the Supermemory integration is credible.
88. As a hackathon presenter, I want demo seed data isolated with `demo=true`, so that loading and clearing demo memories is safe.
89. As a hackathon presenter, I want to pre-seed most demo fragments, so that the recovery moment is reliable.
90. As a hackathon presenter, I want to live-capture one fragment during the demo, so that capture is proven without slowing the story.
91. As a hackathon presenter, I want a dedicated Supermemory Hackathon Demo Project, so that the demo scenario is focused.
92. As a hackathon presenter, I want the Echo Board to surface five strong Echoes for the demo Current Thought, so that the recovery moment is visually compelling.
93. As a hackathon presenter, I want one Revive action to create an obvious Thread Revival, so that the audience remembers the product.
94. As a developer, I want a single local user model, so that the MVP avoids auth and account complexity.
95. As a developer, I want SwiftData to own app state, so that Projects, Recovery Sessions, screenshots, actions, and UI state remain native and reliable.
96. As a developer, I want Supermemory Local to own searchable memory, so that the app meaningfully uses Supermemory retrieval primitives.
97. As a developer, I want the app-generated `fragmentId` to be canonical, so that local screenshots and actions are stable even if Supermemory IDs change.
98. As a developer, I want Supermemory `memoryId` stored as a mapping, so that local records can call search/delete/update APIs safely.
99. As a developer, I want raw HTTP calls to Supermemory Local from Swift, so that no Node or JS bridge is needed.
100. As a developer, I want the MVP to assume Supermemory Local is already running separately, so that bundling and process management stay out of scope.
101. As a developer, I want a small, stable Supermemory API surface, so that integration risk stays limited to health, add, search, delete, and optional update.
102. As a developer, I want Afterthought-owned memories tagged with `user:local` and `afterthought`, so that searches do not pull unrelated Supermemory data.
103. As a developer, I want Session Memories stored separately from Idea Fragments, so that previous discussions can resurface without confusing the capture model.
104. As a developer, I want Delete/Forget to tombstone locally if Supermemory deletion fails, so that UI consistency does not depend on the remote operation succeeding immediately.
105. As a developer, I want Not Now stored only in SwiftData, so that Revival Feedback stays product-local and does not pollute searchable memory.
106. As a developer, I want Revive to update Session Memory context but not require mutation of the original fragment, so that Supermemory remains retrieval-oriented.
107. As a developer, I want a deterministic radial/ring layout, so that the Echo Board is stable and testable without force-directed graph physics.
108. As a developer, I want Thread Revival animation bounded to one signature interaction, so that polish does not become an unbounded animation project.

## Implementation Decisions

- The MVP will be a native SwiftUI macOS 14+ app, not a local web app, Electron app, Tauri app, or hybrid shell.
- The app is single-user local. There is no login, signup, multi-profile support, or cloud account requirement.
- Supermemory Local is expected to run separately. The app defaults to `http://localhost:6767` and allows the base URL to be edited in Settings.
- SwiftUI calls Supermemory Local via raw HTTP. No JS/Node bridge is introduced for the MVP.
- The minimum Supermemory API surface is health/status check, add memory, search memories, delete memory, and optional update memory.
- Supermemory Local stores searchable memory: Distilled Idea Fragment, Capture Rationale, source text/snippet/title/url, Thought Type, Project metadata, Topics, status metadata, timestamps, and Session Memories.
- SwiftData stores product/UI state: Projects, Recovery Sessions, screenshot file paths, canvas/UI state if needed, Revive/Not Now/Forget actions, and local-to-Supermemory ID mappings.
- The app-generated `fragmentId` is canonical. Supermemory `memoryId` is an external mapping stored on local state.
- Source Artifact image files are stored locally on disk. SwiftData stores paths and Supermemory stores only searchable metadata/text references.
- Captures can be Pending Sync, Synced, or Sync Failed.
- Capture works offline by creating local Pending Sync records. Recovery requires a connected Supermemory Local server.
- Forget uses a local Deleted tombstone immediately and queues Supermemory deletion retry if needed.
- Not Now is stored only in SwiftData as project/session-scoped Revival Feedback.
- Revive creates a reusable Revival record linking an Idea Fragment or Session Memory to a Project and Recovery Session at a timestamp.
- Revive does not permanently move an Idea Fragment into a single revived lifecycle state. The same Idea Fragment can be revived multiple times.
- Current Thoughts are saved as Session Memories linked to their Project and Recovery Session.
- Session Memories are searchable alongside Idea Fragments, but Previous Session cards are visually distinct from Idea Fragment cards.
- Previous Session cards support Revive and Not Now only. Normal user-facing Forget for Session Memories is out of scope.
- Idea Fragment lifecycle is Available or Deleted for MVP. Revived is not a one-way lifecycle state.
- Fast Capture requires captured material plus Capture Rationale. Distilled Idea Fragment, Thought Type, Project, and Topics are auto-filled/editable or optional.
- Capture Rationale is mandatory and must pass a lightweight quality check rejecting empty or generic rationales.
- Distilled Idea Fragment is auto-filled from the Capture Rationale or source text and remains editable. It is not an LLM-generated summary in the MVP.
- Thought Types are Spark, Question, Lead, Direction, and Reference.
- Source Types are text, screenshot, url, snippet, article, social, and video. Platform remains optional metadata.
- Article storage means manual URL/excerpt capture, not full article scraping, paywall handling, reader mode, PDF ingestion, or summarization.
- Social/video storage means URL/screenshot/snippet plus Capture Rationale, not embeds, platform auth, scraping, or media download.
- Screenshot capture supports drag/drop and clipboard paste. A custom screenshot tool and OCR are out of scope.
- Project is optional for capture. Captures without Project belong to Inbox, which is a view over projectless fragments, not a Project.
- Project is a lightweight workspace for Current Thoughts, Idea Fragments, Source Artifacts, Echo Boards, Revivals, and timeline activity around a goal.
- Project Home prioritizes Find Echoes, then Fast Capture, then Recent Revivals/Recent Fragments.
- Recovery is explicit. There is no background monitoring or proactive OS watching in the MVP.
- Echo Board is the user-facing screen for a Recovery Session.
- The Echo Board uses a Guided Canvas, not a chat response, search-results page, or fully manual whiteboard.
- The Echo Board renders the Current Thought card at the center and the top five Echoes around it in a deterministic radial/ring layout.
- Users can pan, zoom, and select cards. Manual card dragging is out of scope.
- Candidate Connections are sparse and mean contextual reinforcement between the Current Thought and Echoes or between top Echoes.
- Numeric Revival Score is hidden from the main UI. Visual confidence is shown through distance, brightness, line weight, and labels.
- Confidence labels are Strong Echo, Possible Echo, and Faint Echo.
- Thread Revival is the signature visual moment. It includes card lift, line brightening/draw, lightweight particles, spring snap to inner orbit, Revived pill, Current Thought pulse, and a toast.
- The MVP uses deterministic explanation templates rather than a required external LLM.
- Search queries include Current Thought, Project name/description, and selected topics, but not full Project history.
- Search targets Afterthought-owned memories only, filtered by `user:local`, `afterthought`, available status, and memory kind. It does not hard-filter by Project.
- Supermemory metadata keys are canonicalized around kind, fragment/session IDs, project ID/name, Thought Type, Source Type, platform, status, demo flag, and timestamps.
- Container tags include `user:local`, `afterthought`, `project:{projectId}`, `inbox`, and `demo` where applicable.
- Revival Score initially uses: 0.50 semantic match, 0.20 Unfinishedness, 0.15 Project relevance, 0.10 Forgottenness, and 0.05 Revival Feedback.
- Unfinishedness maps Thought Types to Spark 1.00, Question 0.95, Direction 0.80, Lead 0.65, Reference 0.30.
- Forgottenness uses buckets based on days since last Revival or creation: 0–2 days 0.10, 3–7 days 0.30, 8–21 days 0.60, 22–60 days 0.85, 60+ days 1.00.
- Project relevance uses weighted scope labels: same project 1.00, previous session same project 0.90, same topic/tag overlap 0.70, Inbox 0.50, different project 0.35.
- Revival Feedback mapping is: revived same project 1.00, revived elsewhere 0.70, no feedback 0.50, Not Now in same project 0.15, Not Now in current session 0.00.
- Candidates above a 0.45 Revival Score threshold are preferred. If fewer than three candidates qualify, the best available candidates may appear as weaker/fainter matches.
- Demo seed data is isolated under a dedicated Project with `demo=true`. Clear demo data must only delete demo-tagged records.
- Settings shows Supermemory status, editable base URL, sync status, seed-data controls, and local-first privacy copy.

## Testing Decisions

- The highest-value testing seam is the application feature/service seam that drives the core loop: Fast Capture → local persistence/sync intent → Supermemory search results → reranking → Echo Board presentation → Revive/Not Now/Forget actions. Tests should exercise external behavior through this seam with fake SwiftData-like repositories and a fake Supermemory client.
- Since the repo has no existing application code or prior tests, new tests should be introduced at the highest practical seam rather than at many small implementation seams.
- Tests should verify observable product behavior and state transitions, not SwiftUI implementation details or private helper methods.
- Fast Capture tests should verify that material plus a meaningful Capture Rationale creates a local Idea Fragment, auto-fills a Distilled Idea Fragment, assigns Pending Sync when Supermemory is unavailable, and rejects generic rationale text.
- Sync tests should verify Pending Sync, Synced, Sync Failed, retry behavior, and local tombstone behavior for Forget when Supermemory deletion fails.
- Supermemory client tests should use a fake/local HTTP boundary and verify request intent for health, add, search, delete, and optional update without depending on live Supermemory for unit-level behavior.
- Search/ranking tests should verify that Afterthought-owned available memories are considered, deleted records are filtered, Project is not used as a hard filter, and the Revival Score formula orders candidates correctly.
- Thought Type tests should verify the Unfinishedness mapping for Spark, Question, Direction, Lead, and Reference.
- Forgottenness tests should verify each age bucket and that last Revival date takes precedence over creation date where available.
- Project relevance tests should verify same Project, same Project previous Session Memory, topic overlap, Inbox, and different Project scores.
- Revival Feedback tests should verify same-project Not Now penalties, current-session hiding, prior Revival boosts, and no global suppression.
- Echo Board presenter/view-model tests should verify that the top five candidates are selected, confidence labels are assigned, weak matches are visually classified, and Previous Session cards are visually typed distinctly.
- Echo Board layout tests should verify deterministic radial/ring positions from candidate rank and inner-orbit positioning after Revive.
- Revive tests should verify that a Revival record is created, the candidate becomes visibly revived in presentation state, Recent Revivals update, and Session Memory context includes the revived fragment.
- Not Now tests should verify that a candidate hides immediately in the current session and is penalized for future sessions in the same Project.
- Forget tests should verify that Idea Fragments become Deleted locally, disappear from future recovery, and queue Supermemory deletion when needed.
- Session Memory tests should verify that submitted Current Thoughts are stored and later eligible for recovery alongside Idea Fragments.
- Settings/status tests should verify connected/disconnected states, editable base URL behavior, pending/failed sync counts, and demo seed controls.
- Demo seed tests should verify that demo data is tagged with `demo=true` and clear-demo behavior does not affect non-demo records.
- UI snapshot or lightweight view tests may be useful for the Echo Board and Fast Capture, but they should support the behavior tests rather than replace them.
- Live Supermemory Local integration should be covered by a small manual or optional integration test path because the MVP assumes the local server runs separately at `localhost:6767`.

## Out of Scope

- Voice transcription.
- Screenshot OCR.
- Browser extensions.
- Instagram, X/Twitter, TikTok, YouTube, or other platform scraping.
- Native social embeds.
- Media download.
- Full article scraping, reader mode, paywall handling, PDF ingestion, or article summarization.
- Custom screenshot capture tool.
- Menu bar quick capture.
- Global keyboard shortcut.
- Background monitoring of user activity.
- Proactive notifications.
- Cloud accounts, multi-user auth, or sync between machines.
- Required external LLM calls.
- LLM-generated Distilled Idea Fragments or explanations.
- Full graph database.
- Fully manual infinite whiteboard.
- Card dragging on Echo Board.
- Full document editor or Notion-style workspace.
- Normal user-facing deletion of Session Memories.
- Searching memories from other Supermemory-powered apps.
- Bundling or starting Supermemory Local from inside the app.
- Production distribution, notarization, and installer polish beyond hackathon needs.

## Further Notes

- The repo currently contains domain docs and ADRs but no application code. This spec assumes implementation will begin from a new native SwiftUI macOS app scaffold.
- Existing ADRs must be respected: use a Guided Canvas, build native SwiftUI macOS, split Supermemory searchable memory from SwiftData app state, and model Revive as reusable Revival records.
- Because no issue tracker configuration existed and no git remote was configured, this PRD is published to the local markdown issue tracker convention under `.scratch/` and marked `ready-for-agent`.
- The main demo story should use a dedicated `Supermemory Hackathon Demo` Project, pre-seed most fragments, live-capture one fragment, run Find Echoes, and perform one memorable Thread Revival.
