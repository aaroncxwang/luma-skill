---
name: luma
description: >
  Manage Luma (lu.ma) events via the Luma API and MCP server. Use when creating, updating,
  or managing Luma events, guest lists, invites, or co-hosts programmatically. Covers setup
  of the Luma MCP server (mcporter + luma-events-mcp), creating events with correct UTC times,
  updating event details, sending invites, adding hosts, and listing past guests. Triggers on
  creating a Luma event, updating a Luma event, inviting guests to Luma, setting up Luma,
  connecting the Luma API, or listing Luma events.
---

# Luma Skill

Manage Luma events programmatically via the [luma-events-mcp](https://github.com/montaguegabe/luma-events-mcp) MCP server and `mcporter`.

## Setup (first time)

Run the setup script with the user's Luma API key (get from: Luma → Calendar Settings → API — requires Luma Plus):

```bash
LUMA_API_KEY=secret-xxx bash ~/path/to/skills/luma/scripts/setup.sh
```

To verify the connection afterward:
```bash
export PATH="$HOME/.local/bin:$PATH"
mcporter list luma-events
```

## Usage

Always export PATH before calling mcporter:
```bash
export PATH="$HOME/.local/bin:$PATH"
```

### Common operations

**List events:**
```bash
mcporter call luma-events.list_events
```

**Create event:**
```bash
mcporter call luma-events.create_event \
  name="Event Title" \
  start_at=2026-04-25T17:00:00Z \
  end_at=2026-04-26T17:00:00Z \
  description_md="Your description in **Markdown**."
```

**Update event:**
```bash
mcporter call luma-events.update_event \
  event_id=evt-ABC123 \
  start_at=2026-04-25T17:00:00Z \
  end_at=2026-04-26T17:00:00Z
```

**Send invites:**
```bash
mcporter call luma-events.send_invites \
  --args '{"event_id":"evt-ABC123","guests":[{"email":"user@example.com","name":"User"}]}'
```

**Add co-host:**
```bash
mcporter call luma-events.add_host event_id=evt-ABC123 email=cohost@example.com
```

## Key rules

- **Timezone**: All times must be UTC. PDT = UTC-7 (10 AM PDT → `17:00:00Z`). PST = UTC-8.
- **Cover images**: `cover_url` only accepts lumacdn.com URLs — set covers via Luma UI ("Change Photo").
- **Location**: Requires a Google Maps `place_id` object — omit if unknown and set in UI.
- **Parse `api_id`** from `list_events` output to get the event ID for updates.

## Full API reference

See `references/api.md` for all 9 tools with complete parameter docs and known limitations.
