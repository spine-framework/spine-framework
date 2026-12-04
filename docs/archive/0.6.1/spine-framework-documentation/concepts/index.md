---
title: Concepts
concept: index
status: stable
layer: overview
description: "Mental models for building on Spine: architecture, tenancy, auth, schema design, and the app lifecycle."
audience: [developer]
tags: [architecture, core, custom, apps, types]
related_primitives: []
related_functions: []
related_guides: [create-an-app, create-a-type, create-a-function, write-a-migration]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Concepts

This section explains how the Spine framework is put together and why it behaves the way it does. Where the [Primitives Reference](../reference/primitives/index.md) documents each individual config and runtime table, the concept pages here connect those primitives into the mental models you need to build a custom app correctly: the split between framework and custom code, how multi-tenancy and identity work, how authorization is resolved, how the design schema drives validation and permissions, and how an app moves from files on disk to a running, installed feature.

Read these pages before writing your first custom app. They assume you have skimmed the Primitives Reference but do not require memorizing it — each page links back to the specific primitives and guides you need for deeper detail.

## Pages in this section

- [Spine Way](./spine-way.md) — the ten fundamentals every custom app, function, and migration must satisfy.
- [Architecture Overview](./architecture-overview.md) — the layers of the system and how a request flows through them.
- [Core vs. Custom Boundary](./core-vs-custom-boundary.md) — what belongs in `.framework/` versus `custom/`, and why.
- [Accounts & Tenancy](./accounts-tenancy.md) — how multi-tenant isolation and identity work.
- [Auth, Permissions & RLS](./auth-permissions-rls.md) — how requests are authenticated and authorized.
- [Design Schema](./design-schema.md) — how types define fields, views, and permissions for every record.
- [App Lifecycle](./app-lifecycle.md) — how a custom app goes from scaffold to installed, running feature.
- [Concurrency & Idempotency](./concurrency-and-idempotency.md) — atomic leases, token fencing, and supervising persisted state for single-flight work on serverless.
