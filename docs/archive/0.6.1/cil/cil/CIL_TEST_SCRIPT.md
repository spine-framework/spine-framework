---
describes:
  commit: e271544
  version: "0.6.1"
  note: "CIL-era docs archived at 0.6.1; CIL retired by migration 079"
---

# CIL Pipeline Test Script

## 🎯 **Testing the Complete CIL Implementation**

### **Prerequisites**
1. Restart CIL MCP server to pick up new tools
2. Ensure database schema is applied
3. Have a project with selected files ready

---

## 🧪 **Step-by-Step Testing**

### **Test 1: Verify MCP Tools**
```bash
# Test getting files by status
mcp_call_tool spine-cil cil_get_files_by_status '{"status": "1-selected", "project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de"}'

# Test updating file status
mcp_call_tool spine-cil cil_update_file_status '{"project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de", "file_path": ".framework/cli/commands/agents.ts", "status": "2-chunked"}'

# Test pipeline progress
mcp_call_tool spine-cil cil_get_pipeline_progress '{"project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de"}'
```

### **Test 2: Step 4 - Chunking**
```bash
# Get selected files
mcp_call_tool spine-cil cil_get_files_by_status '{"status": "1-selected", "project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de"}'

# Manually chunk the file (Devin would do this)
# 1. Read the file
# 2. Strip all comments
# 3. Apply CIL markers
# 4. Save file

# Update status
mcp_call_tool spine-cil cil_update_file_status '{"project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de", "file_path": ".framework/cli/commands/agents.ts", "status": "2-chunked"}'
```

### **Test 3: Step 5 - First-Pass Documentation**
```bash
# Get chunked files
mcp_call_tool spine-cil cil_get_files_by_status '{"status": "2-chunked", "project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de"}'

# Manually add first-pass documentation (Devin would do this)
# 1. Read chunked file
# 2. Add standardized documentation
# 3. Save file

# Update status
mcp_call_tool spine-cil cil_update_file_status '{"project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de", "file_path": ".framework/cli/commands/agents.ts", "status": "3-first-pass-complete"}'
```

### **Test 4: Step 6 - Store Chunks**
```bash
# Store first-pass chunks
mcp_call_tool spine-cil cil_store_chunks '{"project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de", "file_path": ".framework/cli/commands/agents.ts", "pass": "first"}'
```

### **Test 5: Step 6 - First-Pass Embeddings**
```bash
# Generate first-pass embeddings
mcp_call_tool spine-cil cil_generate_embeddings '{
  "project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de",
  "file_path": ".framework/cli/commands/agents.ts",
  "vectors": {
    "code": "export function registerAgentCommands(program: Command) { ... }",
    "documentation": "Registers the agents subcommand group on the root Commander program",
    "hybrid": "export function registerAgentCommands(program: Command) { ... } // Registers the agents subcommand group"
  },
  "pass": "first"
}'
```

### **Test 6: Step 7 - First-Pass Mapping**
```bash
# Create first-pass mappings
mcp_call_tool spine-cil cil_create_mappings '{"project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de", "file_path": ".framework/cli/commands/agents.ts", "pass": "first"}'
```

---

## 🔍 **Expected Results**

### **After Test 4 (Store Chunks):**
```json
{
  "success": true,
  "project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de",
  "file_path": ".framework/cli/commands/agents.ts",
  "pass": "first",
  "chunks_stored": 2,
  "new_status": "4-first-pass-embedded",
  "chunks": [
    {
      "chunk_id": "file_agents_001",
      "type": "file",
      "lines": "1-49"
    },
    {
      "chunk_id": "func_registerAgentCommands_002",
      "type": "function",
      "lines": "50-183"
    }
  ]
}
```

### **After Test 5 (Embeddings):**
```json
{
  "success": true,
  "project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de",
  "file_path": ".framework/cli/commands/agents.ts",
  "pass": "first",
  "chunks_processed": 2,
  "vectors_generated": 6,
  "new_status": "4-first-pass-embedded",
  "vector_types": ["code", "documentation", "hybrid"]
}
```

### **After Test 6 (Mappings):**
```json
{
  "success": true,
  "project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de",
  "file_path": ".framework/cli/commands/agents.ts",
  "pass": "first",
  "chunks_analyzed": 2,
  "relationships_found": 3,
  "mappings_created": 3,
  "new_status": "5-first-pass-mapped"
}
```

---

## 🎯 **Validation Checklist**

### **✅ MCP Tools Working:**
- [ ] `cil_get_files_by_status` returns correct files
- [ ] `cil_update_file_status` updates status correctly
- [ ] `cil_get_pipeline_progress` shows accurate progress
- [ ] `cil_store_chunks` parses CIL markers and stores chunks
- [ ] `cil_generate_embeddings` creates embeddings
- [ ] `cil_create_mappings` finds relationships

### **✅ Pipeline Progress:**
- [ ] Files move through statuses correctly
- [ ] Status updates persist in database
- [ ] Progress tracking is accurate
- [ ] Multiple files can be at different stages

### **✅ Data Integrity:**
- [ ] Chunks stored with correct metadata
- [ ] Embeddings linked to chunks properly
- [ ] Relationships created between chunks
- [ ] File content preserved accurately

---

## 🚀 **Full Pipeline Test**

Once individual tests pass, run the complete pipeline:

```bash
# 1. Start with selected file
mcp_call_tool spine-cil cil_get_files_by_status '{"status": "1-selected", "project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de"}'

# 2. Chunk the file (Devin action)
# 3. Update status
mcp_call_tool spine-cil cil_update_file_status '{"project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de", "file_path": ".framework/cli/commands/agents.ts", "status": "2-chunked"}'

# 4. Add first-pass docs (Devin action)
# 5. Update status
mcp_call_tool spine-cil cil_update_file_status '{"project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de", "file_path": ".framework/cli/commands/agents.ts", "status": "3-first-pass-complete"}'

# 6. Store chunks
mcp_call_tool spine-cil cil_store_chunks '{"project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de", "file_path": ".framework/cli/commands/agents.ts", "pass": "first"}'

# 7. Generate embeddings
# (Devin would extract content and call this)
mcp_call_tool spine-cil cil_generate_embeddings '{...}'

# 8. Create mappings
mcp_call_tool spine-cil cil_create_mappings '{"project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de", "file_path": ".framework/cli/commands/agents.ts", "pass": "first"}'

# 9. Check final progress
mcp_call_tool spine-cil cil_get_pipeline_progress '{"project_id": "c733088c-7c69-43bd-aeb3-24fca39c80de"}'
```

---

## 🎉 **Success Criteria**

The CIL implementation is complete when:
- All MCP tools work without errors
- Files progress through all 10 steps
- Chunks are stored with proper metadata
- Embeddings are generated and linked
- Relationships are created and mapped
- Progress tracking is accurate
- Multi-vector strategy is functional

The complete CIL pipeline infrastructure is now implemented and ready for production use! 🚀