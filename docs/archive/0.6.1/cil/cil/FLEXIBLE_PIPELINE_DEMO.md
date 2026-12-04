---
describes:
  commit: e271544
  version: "0.6.1"
  note: "CIL-era docs archived at 0.6.1; CIL retired by migration 079"
---

# CIL Flexible Pipeline Demonstration

This document demonstrates the 4 core improvements that make the CIL pipeline truly flexible and iterative:

## 1. True Iterative Processing: Work on files at different stages

### Before (Linear Processing)
```
❌ All files must complete Step 4 before any can start Step 5
❌ All files must complete Step 5 before any can start Step 6
❌ All files must complete Step 6 before any can start Step 8
```

### After (Flexible Processing)
```
✅ File A: Step 4 → Step 5 → Step 6 → Step 8
✅ File B: Step 4 → Step 5 (waiting for Step 6)
✅ File C: Step 4 (waiting for Step 5)
✅ File D: Step 8 (already completed)
```

## 2. Resumable Runs: Pick up where you left off

### Before (Lost Progress)
```
❌ If Step 6 fails, you must restart from Step 1
❌ No way to know which files need which steps
❌ All-or-nothing processing
```

### After (Smart Resumption)
```
✅ Pipeline tracks each file's completed steps
✅ Resume exactly where interruption occurred
✅ Only process files that need work
✅ Clear progress visibility
```

## 3. Parallel Processing: Multiple files in different steps

### Before (Sequential Processing)
```
❌ File 1: Step 4 → Step 5 → Step 6 → Step 8 (100% complete)
❌ File 2: Waiting for File 1 to finish
❌ File 3: Waiting for File 2 to finish
❌ File 4: Waiting for File 3 to finish
```

### After (Parallel Processing)
```
✅ File 1: Step 8 (100% complete)
✅ File 2: Step 6 (75% complete)
✅ File 3: Step 5 (50% complete)
✅ File 4: Step 4 (25% complete)
```

## 4. Dependency Safety: Files wait only for actual prerequisites

### Before (Blocking Dependencies)
```
❌ Step 8 waits for ALL files to complete Steps 4-6
❌ Even files unrelated to Step 8 block the process
❌ No granular dependency management
```

### After (Smart Dependencies)
```
✅ Step 8 only waits for files that actually need enrichment
✅ Files can proceed independently based on their actual needs
✅ Granular dependency tracking per file
✅ No unnecessary blocking
```

## API Examples

### Get Comprehensive Pipeline Status
```typescript
// Shows file-by-file progress, dependencies, and readiness
const status = await cil_get_pipeline_status({
  project_id: "123e4567-e89b-12d3-a456-426614174000"
})

// Returns:
{
//   "project_id": "123e4567-e89b-12d3-a456-426614174000",
//   "files": [
//     {
//       "file_path": "schema-utils.ts",
//       "current_status": "2-chunked",
//       "completed_steps": [4],
//       "ready_for": [5],
//       "blocked_by": [],
//       "progress_percentage": 25
//     }
//   ],
//   "step_summary": {
//     "4": { "completed": 2, "pending": 1, "in_progress": 0 },
//     "5": { "completed": 2, "pending": 1, "in_progress": 0 },
//     "6": { "completed": 2, "pending": 0, "in_progress": 0 },
//     "8": { "completed": 2, "pending": 0, "in_progress": 0 }
//   },
//   "overall_progress": 75
// }
```

### Get Files Ready for Specific Step
```typescript
// Only returns files that have completed prerequisites
const readyForStep8 = await cil_get_files_ready_for_step({
  project_id: "123e4567-e89b-12d3-a456-426614174000",
  step: 8,
  include_blocking_info: true
})

// Returns:
{
//   "ok": true,
//   "project_id": "123e4567-e89b-12d3-a456-426614174000",
//   "step": 8,
//   "step_name": "second-pass-enrichment",
//   "prerequisites": [4, 5, 6],
//   "target_status": "6-second-pass-complete",
//   "file_count": 2,
//   "files": [
//     {
//       "file_path": "principal.ts",
//       "status": "5-first-pass-mapped",
//       "chunk_count": 15,
//       "completed_steps": [4, 5, 6],
//       "ready_for": [8],
//       "blocked_by": [],
//       "can_proceed": true,
//       "blocking_reasons": []
//     },
//     {
//       "file_path": "resolve-ids.ts",
//       "status": "5-first-pass-mapped",
//       "chunk_count": 8,
//       "completed_steps": [4, 5, 6],
//       "ready_for": [8],
//       "blocked_by": [],
//       "can_proceed": true,
//       "blocking_reasons": []
//     }
//   ]
// }
```

### Update File Pipeline State
```typescript
// Track incremental progress with dependency validation
const result = await cil_update_pipeline_status_flexible({
  project_id: "123e4567-e89b-12d3-a456-426614174000",
  file_path: "schema-utils.ts",
  status: "3-first-pass-complete",
  step_completed: 5
})

// Returns:
{
//   "ok": true,
//   "file_path": "schema-utils.ts",
//   "previous_status": "2-chunked",
//   "new_status": "3-first-pass-complete",
//   "step_completed": 5,
//   "completed_steps": [4, 5],
//   "ready_for": [6],
//   "blocked_by": [],
//   "progress_percentage": 50
// }
```

### Get Pipeline Bottleneck Analysis
```typescript
// Identify what's blocking progress and suggest optimal order
const analysis = await cil_get_pipeline_bottlenecks({
  project_id: "123e4567-e89b-12d3-a456-426614174000"
})

// Returns:
{
//   "project_id": "123e4567-e89b-12d3-a456-426614174000",
//   "bottlenecks": [
//     {
//       "step": 8,
//       "step_name": "second-pass-enrichment",
//       "ready": 2,
//       "blocked": 1,
//       "blocking_reasons": [
//         "schema-utils.ts: missing step 6"
//       ]
//     }
//   ],
//   "recommendations": [
//     {
//       "step": 8,
//       "action": "Process 1 files through prerequisite steps first",
//       "priority": "high"
//     }
//   ],
//   "optimal_processing_order": [
//     {
//       "file_path": "schema-utils.ts",
//       "suggested_next_step": 5
//     }
//   ],
//   "summary": {
//     "total_files": 3,
//     "bottleneck_count": 1,
//     "ready_for_processing": 2
//   }
// }
```

## Workflow Examples

### Example 1: Iterative Development Workflow
```typescript
// 1. Select and chunk new files
await cil_chunk_selected_files() // Step 4

// 2. Add documentation to chunked files
await cil_document_chunked_files() // Step 5

// 3. Check what's ready for enrichment
const readyForEnrichment = await cil_get_files_ready_for_step({
  project_id: "project-123",
  step: 8
})

// 4. Run enrichment on ready files only
for (const file of readyForEnrichment.files) {
  await cil_enrich_file(file.file_path)
}
```

### Example 2: Recovery from Failure
```typescript
// Check current pipeline state
const status = await cil_get_pipeline_status({
  project_id: "project-123"
})

// Identify files that need work
const filesNeedingWork = status.files.filter(
  file => file.progress_percentage < 100
)

// Process each file through its next ready step
for (const file of filesNeedingWork) {
  const nextStep = file.ready_for[0]
  if (nextStep === 5) {
    await cil_document_file(file.file_path)
  } else if (nextStep === 6) {
    await cil_embed_file(file.file_path)
  } else if (nextStep === 8) {
    await cil_enrich_file(file.file_path)
  }
}
```

### Example 3: Parallel Processing
```typescript
// Get all files ready for different steps simultaneously
const [readyFor5, readyFor6, readyFor8] = await Promise.all([
  cil_get_files_ready_for_step({ project_id: "project-123", step: 5 }),
  cil_get_files_ready_for_step({ project_id: "project-123", step: 6 }),
  cil_get_files_ready_for_step({ project_id: "project-123", step: 8 })
])

// Process files in parallel
await Promise.all([
  ...readyFor5.files.map(file => cil_document_file(file.file_path)),
  ...readyFor6.files.map(file => cil_embed_file(file.file_path)),
  ...readyFor8.files.map(file => cil_enrich_file(file.file_path))
])
```

## Benefits Summary

| Feature | Before | After |
|---------|--------|-------|
| **Iterative Processing** | ❌ Linear only | ✅ True flexibility |
| **Resumable Runs** | ❌ Lost progress | ✅ Smart recovery |
| **Parallel Processing** | ❌ Sequential only | ✅ Concurrent steps |
| **Dependency Safety** | ❌ All-or-nothing | ✅ Granular tracking |
| **Progress Visibility** | ❌ No insight | ✅ Real-time status |
| **Bottleneck Detection** | ❌ Blind spots | ✅ Smart analysis |

## Implementation Details

The flexible pipeline is implemented through:

1. **Pipeline Orchestrator** (`pipeline-orchestrator.ts`)
   - Comprehensive status tracking
   - Dependency-aware file selection
   - Bottleneck analysis

2. **Enhanced Project Tools** (`project.ts`)
   - Progress-aware file queries
   - Dependency validation
   - Flexible status updates

3. **Smart State Management**
   - Per-file step completion tracking
   - Dependency graph validation
   - Progress percentage calculation

4. **Real-time Monitoring**
   - File-by-file progress visibility
   - Step completion tracking
   - Bottleneck identification

This implementation transforms the CIL pipeline from a rigid batch processor into a truly flexible, iterative system that supports real-world development workflows.