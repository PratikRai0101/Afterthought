# Split searchable memory from app state

The app will store searchable thought content in Supermemory Local and product/UI state in SwiftData. Supermemory owns retrieval-oriented data such as Distilled Idea Fragments, Capture Rationales, source text, Thought Type, project metadata, tags, status, and timestamps; SwiftData owns Projects, Recovery Sessions, screenshot file paths, canvas/UI state, user actions, and mappings to Supermemory memory IDs.

## Considered Options

- Store everything in Supermemory: maximizes Supermemory usage, but makes UI state and local files awkward.
- Store everything in app storage: simpler control, but weakens the core hackathon requirement and loses Supermemory retrieval primitives.
- Split memory from app state: keeps Supermemory central for search while preserving reliable native app state.
