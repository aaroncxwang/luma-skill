# Luma API Reference

## Available MCP Tools (via mcporter)

All tools called as: `mcporter call luma-events.<tool> [args]`

### list_events
List all events on the calendar. No arguments.
```
mcporter call luma-events.list_events
```
Returns array of entries with `api_id`, `name`, `start_at`, `end_at`, `url`.

### create_event
```
mcporter call luma-events.create_event \
  name="Event Title" \
  start_at=2026-04-25T17:00:00Z \
  end_at=2026-04-26T17:00:00Z \
  description_md="Markdown description"
```
- `start_at` / `end_at`: ISO 8601 UTC. Convert from local time (PDT = UTC-7, PST = UTC-8).
- `location`: Google Maps place_id object — omit if uncertain; easier to set in UI.
- `cover_url`: Must be a lumacdn.com URL. Cannot use external URLs. Upload cover manually via Luma UI.
- Returns event object with `api_id` (e.g. `evt-ABC123`) and `url`.

### update_event
```
mcporter call luma-events.update_event \
  event_id=evt-ABC123 \
  name="New Title" \
  start_at=2026-04-25T17:00:00Z \
  end_at=2026-04-26T17:00:00Z \
  description_md="Updated description"
```
- `cover_url` update via API returns 400 — must be set via Luma UI.
- Update one logical group of fields at a time if unsure (time fields together, description separately).

### get_event
```
mcporter call luma-events.get_event event_id=evt-ABC123
```

### get_guests / get_guest
```
mcporter call luma-events.get_guests event_id=evt-ABC123
mcporter call luma-events.get_guest event_id=evt-ABC123 guest_id=gst-XYZ
```

### send_invites
```
mcporter call luma-events.send_invites \
  event_id=evt-ABC123 \
  --args '{"event_id":"evt-ABC123","guests":[{"email":"user@example.com","name":"User Name"}]}'
```

### add_host
```
mcporter call luma-events.add_host \
  event_id=evt-ABC123 \
  email=cohost@example.com \
  name="Co-host Name"
```

### get_all_past_guests
Returns de-duplicated guest list across all past events. Useful for building invite lists.
```
mcporter call luma-events.get_all_past_guests
```

## Timezone Reference
- PDT (Apr–Oct): UTC-7 → 10:00 AM PDT = 17:00 UTC
- PST (Nov–Mar): UTC-8 → 10:00 AM PST = 18:00 UTC

## Known Limitations
- `cover_url` in `update_event` only accepts lumacdn.com URLs — set cover via UI
- `create_event` location requires Google Maps `place_id` — omit if unknown
- `registration_mode` (approval required vs open) not exposed via API — set in UI
- Event duplication not supported via API
