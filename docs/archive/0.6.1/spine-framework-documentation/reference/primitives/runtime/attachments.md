---
title: Attachments
primitive: attachments
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [runtime, attachments, items, crud]
related_primitives: [items, threads]
related_functions: [admin-data]
description: "File attachment metadata linked to records with access control."
related_guides: [create-a-type, add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Attachments

## Purpose

File attachments associated with records.

## Problem it solves

You need to upload, store, and retrieve files tied to specific records with access control.

**Why it exists (5-whys):**

1. "Record has files" is universal — tickets, records, messages all need it; per-type file columns mean per-type upload/storage/permission plumbing.
2. The table stores file metadata, not blobs: binary lives in object storage (`storage_path` + `storage_provider`), the row holds what queries need — filename, size, mime, provenance.
3. `type_id` + typed attachments let apps declare kinds (invoice vs screenshot vs contract) with their own schema and permissions.
4. `uploaded_by` + `account_id` + RLS ride on the same governance as every other record — files are the most common leak vector, so access control can't be bespoke.
5. **Root:** files are a capability every domain needs but none should rebuild — the attachment row decouples "this record has files" (governed data) from "the file's bytes" (provider storage), so storage stays swappable and access stays governed. *(confirmed 2026-11-13)*

See the long-form article: [Why attachments exists](../../../../articles/attachments.md).

## What it stores / does

- Stores metadata (filename, MIME type, size, storage path/URL) and links to the parent record via `target_type`/`target_id`.
- Actual file storage typically uses Supabase Storage or another configured provider; the row itself does not hold the file bytes.

## How it works

**Backend:** `.framework/functions/admin-data.ts` serves the `attachments` entity for generic CRUD.

**Frontend:** File upload widgets in generic detail forms (driven by `file`/`image` field `data_type`s) or custom components.

## When to use it in a custom app

Use attachments when users need to upload screenshots, documents, or exports against a record, such as a support ticket or a deal.

## How to use it

```tsx
await apiFetch('/api/admin-data?entity=attachments', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    entity: 'attachments',
    type_slug: 'file_attachment',
    target_type: 'items',
    target_id: ticketId,
    data: { filename: 'screenshot.png', url: storageUrl }
  })
})
```

## Gotchas / rules

- `attachments` stores metadata, not necessarily the blob. File upload handling depends on your storage backend configuration.
- RLS must be configured so users can only see attachments for records they can access; do not assume storage-level access control alone is sufficient.
- Currently unused in the audited deployment (0 rows) — verify upload flows end-to-end before relying on this primitive in production.

## Related docs

- [Runtime primitives index](index.md)
- [Items](items.md)
- [Threads](threads.md)
