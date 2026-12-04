---
describes:
  commit: e271544
  version: "0.6.1"
  note: "CIL-era docs archived at 0.6.1; CIL retired by migration 079"
---

# CIL UI Migration Guide: From Linear to Flexible Pipeline

This guide shows how to update the existing CIL UI to support the new flexible pipeline architecture.

## 🚨 Current Problems with Existing UI

### 1. Linear Pipeline Assumption
```typescript
// ❌ OLD: Linear pipeline steps
const PIPELINE_STEPS: PipelineStep[] = [
  { sourceStatus: '1-selected', targetStatus: '2-chunked' },
  { sourceStatus: '2-chunked', targetStatus: '3-first-pass-complete' },
  { sourceStatus: '5-first-pass-mapped', targetStatus: '6-second-pass-complete' },
]
```

**Problem**: Assumes all files must complete Step 4 before any can start Step 5.

### 2. All-or-Nothing Progress
```typescript
// ❌ OLD: Simple status counting
const activeCount = files.filter(f => f.status === step.targetStatus).length
const stepDone = activeCount >= fileCount && fileCount > 0
```

**Problem**: No visibility into files at different stages simultaneously.

### 3. No Dependency Awareness
```typescript
// ❌ OLD: No dependency tracking
interface PipelineStep {
  sourceStatus?: CilFileStatus
  targetStatus: CilFileStatus
}
```

**Problem**: No understanding of prerequisites or what blocks progress.

## ✅ New Flexible Pipeline UI Features

### 1. True Iterative Processing
- Files can be at different pipeline stages simultaneously
- Real-time progress tracking per file
- Dependency-aware file selection

### 2. Resumable Runs
- Progress tracking per file
- Smart recovery from failures
- Clear visibility into what needs work

### 3. Parallel Processing
- Multiple files in different steps
- No unnecessary blocking
- Optimal processing order

### 4. Dependency Safety
- Prerequisite validation
- Bottleneck analysis
- Smart recommendations

## 🛠️ Migration Steps

### Step 1: Update Pipeline Status Types

```typescript
// ✅ NEW: Enhanced file state tracking
interface FilePipelineState {
  file_path: string
  current_status: string
  completed_steps: number[]
  ready_for: number[]
  blocked_by: number[]
  progress_percentage: number
}

interface PipelineStatus {
  project_id: string
  files: FilePipelineState[]
  step_summary: Record<number, { completed: number; pending: number; in_progress: number }>
  overall_progress: number
}
```

### Step 2: Replace Linear Step Definition

```typescript
// ✅ NEW: Dependency-aware step definition
const PIPELINE_STEPS = {
  4: { name: 'chunking', prerequisites: [], target_status: '2-chunked' },
  5: { name: 'first-pass-documentation', prerequisites: [4], target_status: '3-first-pass-complete' },
  6: { name: 'first-pass-embedding', prerequisites: [5], target_status: '5-first-pass-mapped' },
  8: { name: 'second-pass-enrichment', prerequisites: [4, 5, 6], target_status: '6-second-pass-complete' }
} as const
```

### Step 3: Update Progress Calculation

```typescript
// ✅ NEW: Smart progress tracking
function calculateStepProgress(step: number, files: FilePipelineState[]) {
  const completed = files.filter(f => f.completed_steps.includes(step)).length
  const ready = files.filter(f => f.ready_for.includes(step)).length
  const inProgress = files.filter(f => f.current_status === PIPELINE_STEPS[step].target_status).length
  
  return { completed, ready, inProgress }
}
```

### Step 4: Add Dependency-Aware File Selection

```typescript
// ✅ NEW: Get files ready for specific step
async function getFilesReadyForStep(projectId: string, step: number) {
  const response = await apiFetch('/mcp/spine-cil/cil_get_files_ready_for_step', {
    method: 'POST',
    body: JSON.stringify({ 
      project_id: projectId, 
      step, 
      include_blocking_info: true 
    })
  })
  return response.json()
}
```

### Step 5: Add Bottleneck Analysis

```typescript
// ✅ NEW: Identify what blocks progress
async function getBottleneckAnalysis(projectId: string) {
  const response = await apiFetch('/mcp/spine-cil/cil_get_pipeline_bottlenecks', {
    method: 'POST',
    body: JSON.stringify({ project_id: projectId })
  })
  return response.json()
}
```

## 🎨 UI Component Updates

### 1. Replace Linear Pipeline View

```typescript
// ❌ OLD: Linear step progression
<LinearPipelineSteps steps={PIPELINE_STEPS} project={project} />

// ✅ NEW: Flexible pipeline dashboard
<FlexiblePipelineDashboard projectId={projectId} />
```

### 2. Add File Progress Cards

```typescript
// ✅ NEW: Per-file progress tracking
function FileProgressCard({ file, onProcess }: { 
  file: FilePipelineState
  onProcess: (filePath: string, step: number) => void 
}) {
  const nextStep = file.ready_for[0]
  const canProceed = nextStep !== undefined

  return (
    <Card>
      <CardContent>
        <div className="flex justify-between">
          <span>{file.file_path}</span>
          <Badge>{Math.round(file.progress_percentage)}%</Badge>
        </div>
        <Progress value={file.progress_percentage} />
        {canProceed && (
          <Button onClick={() => onProcess(file.file_path, nextStep)}>
            Process {STEP_LABELS[nextStep]}
          </Button>
        )}
      </CardContent>
    </Card>
  )
}
```

### 3. Add Step Summary Cards

```typescript
// ✅ NEW: Step-level progress with ready file counts
function StepSummaryCard({ step, summary, onProcess }: {
  step: number
  summary: { completed: number; pending: number; in_progress: number }
  onProcess: (step: number) => void
}) {
  const total = summary.completed + summary.pending + summary.in_progress
  const progress = total > 0 ? (summary.completed / total) * 100 : 0

  return (
    <Card>
      <CardContent>
        <div className="flex justify-between">
          <h4>{STEP_LABELS[step]}</h4>
          <Badge>{Math.round(progress)}%</Badge>
        </div>
        <Progress value={progress} />
        {summary.pending > 0 && (
          <Button onClick={() => onProcess(step)}>
            Process {summary.pending} ready files
          </Button>
        )}
      </CardContent>
    </Card>
  )
}
```

### 4. Add Bottleneck Alerts

```typescript
// ✅ NEW: Bottleneck detection and recommendations
function BottleneckAlert({ bottleneck }: { 
  bottleneck: BottleneckAnalysis['bottlenecks'][0] 
}) {
  return (
    <Alert>
      <AlertTriangle className="h-4 w-4" />
      <AlertDescription>
        <div className="flex justify-between">
          <span>{bottleneck.step_name}</span>
          <Badge variant="destructive">High Priority</Badge>
        </div>
        <div className="mt-2">
          {bottleneck.ready} ready, {bottleneck.blocked} blocked
        </div>
        <ul className="list-disc list-inside">
          {bottleneck.blocking_reasons.map((reason, i) => (
            <li key={i}>{reason}</li>
          ))}
        </ul>
      </AlertDescription>
    </Alert>
  )
}
```

## 🚀 Implementation Strategy

### Phase 1: Backend Integration
1. Update MCP server registration to include new tools
2. Test new API endpoints
3. Verify data flow

### Phase 2: UI Migration
1. Add new flexible pipeline page
2. Update existing ingestion page
3. Add progress tracking components

### Phase 3: Feature Enhancement
1. Add real-time updates
2. Implement batch processing
3. Add smart recommendations

### Phase 4: Polish & Testing
1. User experience testing
2. Performance optimization
3. Documentation updates

## 📊 Benefits of Migration

| Feature | Before | After |
|---------|--------|-------|
| **Processing Model** | Linear only | ✅ True flexibility |
| **Progress Visibility** | All-or-nothing | ✅ Per-file tracking |
| **Dependency Management** | None | ✅ Smart validation |
| **Error Recovery** | Lost progress | ✅ Smart resumption |
| **User Experience** | Confusing | ✅ Clear guidance |
| **Processing Speed** | Sequential | ✅ Parallel |

## 🔧 Quick Start

To use the new flexible pipeline immediately:

1. **Add the new page** to your router:
```typescript
// Add to your route configuration
<Route path="/cil/:id/flexible" element={<FlexiblePipelinePage />} />
```

2. **Update the MCP server** to include new tools (already done)

3. **Test the new UI** with your existing project

4. **Migrate existing users** gradually with clear messaging

The flexible pipeline transforms the user experience from a frustrating, linear process to a smooth, intuitive workflow that supports real development patterns!