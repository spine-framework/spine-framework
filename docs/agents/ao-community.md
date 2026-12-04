---
title: "AO Community — app notes"
kind: reference
verified_against: d3dd0efc
verified_on: 2026-12-03
source_files:
  - custom/apps/ao-community/
---

# AO Community — app notes

> Depth doc — loaded when working in `custom/apps/ao-community/`.
> Index: `AGENTS.md` → "Path triggers". Read `decisions/` before touching
> the data model or notify path.

- **Module, not app**: mounts into answer-once via `module.tsx` discovered
  by `import.meta.glob('../ao-*/module.tsx')` in AO's `index.tsx`
  (`renderer: "none"`, `app_type: "data"`). Deleting the directory removes
  the feature — that absence is the uninstall path.
- **Items only**: `ao_disc_channel`/`post`/`reply` are `scope: platform`
  items — the only record kind with a cross-account RLS branch. Follows are
  `ao_disc_follow` items in each follower's own account; native watchers
  cannot see across accounts.
- **Notify path**: `item_created` trigger → `make_scenario` stage →
  `aoc-internal` integration → `custom_aocomm-notify` (service role).
  `http_request` cannot express this: literal URLs, no `{{env.*}}`
  templating, and `assertPublicOutboundUrl` blocks localhost. The scenario
  URLs + `INTERNAL_INVOKE_SECRET` credential are written by
  `npx ao-community setup`, not seeded.
- **Edit-own is UI-only**: record_permissions grant `update` to all roles —
  `created_by === user.id` gates the Edit button (decision 0003).
- **Tombstones**: `is_active=false` renders `[Removed]`; side-thread replies
  stay reachable. Channel lists show active posts only (v1).
- **jsonb filters**: admin-data list accepts `data->><field>` params —
  URL-encode as `data-%3E%3E<field>=` (e.g. `data-%3E%3Eroot_post_id=`).
