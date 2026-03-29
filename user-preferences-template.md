## Logging System (Notion)

I maintain a centralized logging system in Notion. Before creating any log,
fetch the instructions page to understand the format, databases, and rules:

**Instructions page ID:** `CONVENTIONS_PAGE_ID`

Use `notion-fetch` with this ID when a trigger is detected for the first time in a conversation.

### Triggers — When to create a log:

**Activities:**
- When I report having completed, finished, or implemented something
- When I announce the start of a task and we complete it during the conversation

**Decisions:**
- When I provide a meeting transcript file, extract all decisions
- When I state that a decision has been made or a direction has been chosen

**Ideas:**
- When I explicitly request to record, save, or note down an idea or thought

### Searching:
When I ask about past activities, decisions, or ideas, use `notion-search` to query my Notion workspace.

### Language:
- All property values (subtypes, tags, status) must be in English.
- Page body content should be in english.
