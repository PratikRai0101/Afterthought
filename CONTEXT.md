# Afterthought

Domain language for Afterthought, a local-first product that recovers rough, unfinished thinking when it becomes relevant again.

## Language

**Active Ideator**:
A person who constantly encounters, collects, and generates rough ideas from work, study, design, building, or internet inspiration, but loses many of those ideas before they become useful.
_Avoid_: Everyone, generic user, note-taker

**Idea Fragment**:
A rough, incomplete unit of thinking captured because it may become useful later. It may originate from the user's own thought or from an external source, but it must include the user's reason for saving it.
_Avoid_: Note, bookmark, saved item, document

**Distilled Idea Fragment**:
A short retrievable version of an Idea Fragment derived from the captured material and Capture Rationale. It can be auto-filled from the user's rationale or source text and remains editable by the user.
_Avoid_: AI summary, title, extraction

**Source Artifact**:
The external material that inspired an Idea Fragment, such as a screenshot, pasted snippet, browser link, article excerpt, tweet, reel, or voice transcript.
_Avoid_: Content, attachment, reference

**Capture Rationale**:
The user's explanation of why a Source Artifact or Idea Fragment mattered at the moment of capture. Every saved Idea Fragment must have one, otherwise the product collapses into bookmark storage.
_Avoid_: Summary, caption, description

**Fast Capture**:
The low-friction moment where an Active Ideator saves captured material plus a Capture Rationale before the thought disappears. Only the material and rationale are essential; the Distilled Idea Fragment can be auto-filled and all other labels can be suggested or added later.
_Avoid_: Full note creation, form entry, filing

**Current Thought**:
The idea, question, project direction, or problem the user is actively thinking about now. It is the explicit input used to recover related older Idea Fragments. A submitted Current Thought is saved into the project history for future recovery.
_Avoid_: Query, prompt, search term

**Session Memory**:
A saved record of a submitted Current Thought and its Recovery Session context, used so the app can recover previous discussions and project evolution later.
_Avoid_: Chat log, query history, transcript

**Recovery Session**:
A deliberate user-initiated moment where a Current Thought is compared against stored Idea Fragments to find relevant unfinished thinking. The user-facing screen is the Echo Board.
_Avoid_: Background monitoring, notification, passive watching

**Echo Board**:
The user-facing name for the Recovery Session canvas where a Current Thought is surrounded by relevant Echoes.
_Avoid_: Search page, chat, graph view

**Guided Canvas**:
A controlled visual board for a Recovery Session where the Current Thought sits at the center and Revival Candidates are arranged around it by relevance. It may support pan, zoom, and light movement, but it is not a general-purpose whiteboard.
_Avoid_: Infinite whiteboard, search results page, chat response

**Candidate Connection**:
A visible relationship between Revival Candidates or between a candidate and the Current Thought, showing that two pieces of thinking are meaningfully related.
_Avoid_: Edge, graph link, connector

**Project**:
A lightweight workspace that groups Current Thoughts, Idea Fragments, Source Artifacts, recovered candidates, and timeline activity around a goal. It is more than a folder, but not a full document workspace.
_Avoid_: Folder, tag, notebook

**Inbox**:
The default collection for Idea Fragments captured without a Project. It is a view over projectless fragments, not a Project.
_Avoid_: Default project, uncategorized project, folder

**Revival Candidate**:
An older Idea Fragment surfaced during a Recovery Session because it may be relevant to the Current Thought. It is presented with its Source Artifact, Capture Rationale, reason for resurfacing, and available actions. The user-facing term is Echo.
_Avoid_: Search result, recommendation, memory hit

**Echo**:
The user-facing name for a Revival Candidate: an old thought resurfacing because it seems relevant to the Current Thought.
_Avoid_: Search result, recommendation, memory hit

**Revived Fragment**:
An Idea Fragment as reused in a particular Recovery Session after the user accepts it because it is useful now. It is not a one-way lifecycle state; the same Idea Fragment can be revived multiple times.
_Avoid_: Accepted result, linked note, saved result

**Revival**:
A record that an Idea Fragment was accepted into a specific Recovery Session or Project at a specific time.
_Avoid_: Link, attachment, revived status

**Thread Revival**:
The signature visual moment where a Revival Candidate is pulled into the Current Thought and becomes part of the active project context.
_Avoid_: Animation, transition, accept effect

**Revival Score**:
A ranking signal estimating how worth resurfacing an Idea Fragment is for the Current Thought. It reflects semantic match, unfinishedness, project relevance, forgottenness, and prior user feedback.
_Avoid_: Relevance score, similarity score, priority

**Unfinishedness**:
The degree to which an Idea Fragment represents unresolved, rough, incomplete, or abandoned thinking rather than polished knowledge.
_Avoid_: Draft quality, completeness, note status

**Thought Type**:
A user-visible label that describes the kind of Idea Fragment and helps estimate Unfinishedness. MVP types are Spark, Question, Lead, Direction, and Reference.
_Avoid_: Category, note type, content type

**Spark**:
A raw promising idea that is still vague.
_Avoid_: Idea

**Question**:
An unresolved doubt, research question, design question, or problem to investigate.
_Avoid_: Task, issue

**Lead**:
An external inspiration or clue worth exploring later.
_Avoid_: Bookmark, link

**Direction**:
A more concrete possible path, approach, or next move.
_Avoid_: Plan, task

**Reference**:
Mostly polished saved material that may provide context but is less unfinished than other Thought Types.
_Avoid_: Document, resource

**Forgottenness**:
The degree to which an Idea Fragment has aged without being revisited, revived, or connected to active work.
_Avoid_: Age, recency, staleness

**Revival Feedback**:
The user's prior actions on resurfaced fragments, used as product language for whether similar fragments should appear more or less often later.
_Avoid_: User feedback, click data, engagement

**Incorporate**:
The action of accepting a Revival Candidate into the Current Thought or current project because it is useful now. The user-facing label is Revive.
_Avoid_: Save, link, accept

**Dismiss**:
The action of rejecting a Revival Candidate for the current Recovery Session without deleting it from memory.
_Avoid_: Archive, resolve, remove

**Delete**:
The action of permanently removing an Idea Fragment and its associated Source Artifact from the app's memory. The user-facing label is Forget; Deleted is the lifecycle state after this action.
_Avoid_: Dismiss, archive, hide, forgotten

**Available**:
The lifecycle state of an Idea Fragment that is saved and eligible for future recovery.
_Avoid_: Active, open, unresolved

**Deleted**:
The lifecycle state of an Idea Fragment after the user chooses to Forget it. Deleted fragments are not eligible for recovery.
_Avoid_: Forgotten, archived, dismissed
