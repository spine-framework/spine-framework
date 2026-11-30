---
title: "SJ-06 — The docs were lying"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# SJ-06 — The docs were lying

"The docs were lying" sounds harsher than "the docs had drifted," but it is
the more useful phrasing. A stale technical document does not merely fail to
help. It actively misleads by arriving with the tone of authority.

That realization hit hard. Spine had documentation that was not obviously
broken, but no longer properly tethered to source truth. Some pages were
current. Some were historical. Some were merely surviving. The problem was
not lack of effort. The problem was that nothing in the process forced a page
to remain honest when the code moved.

The broader lesson is that documentation quality is not measured by volume.
It is measured by the quality of the relationship between the words and the
thing they claim to describe. If that relationship is weak, the docs become a
source of confident error.

The fix was not to write more. It was to tighten the contract. A page had to
either be living and verified, or point-in-time and archived, or gone. No
third state. No comfortable limbo where old guidance hangs around sounding
fresh.

Once you see stale docs this way, the requirement becomes obvious: truth
maintenance is part of the product. The words around the code are part of the
runtime environment for both humans and agents.
