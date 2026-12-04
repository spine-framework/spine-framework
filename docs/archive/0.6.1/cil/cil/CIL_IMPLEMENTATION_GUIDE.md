---
describes:
  commit: e271544
  version: "0.6.1"
  note: "CIL-era docs archived at 0.6.1; CIL retired by migration 079"
---

# CIL Pipeline Implementation Guide

## 🎯 **Current Status**

### **✅ Completed:**
- **CIL MCP Tools**: 6 new tools implemented in `project.ts`
- **Agent Instructions**: Complete 10-step pipeline documented
- **Multi-Vector Strategy**: 9 specialized vectors defined
- **Standardized Templates**: File-type-specific documentation templates

### **🔄 Ready for Testing:**
- **Step-Based Processing**: Files can be processed at different stages
- **Status Management**: Individual file tracking
- **Incremental Processing**: Add files anytime without reprocessing

---

## 🚀 **Implementation Steps**

### **1. Test CIL MCP Tools**
```bash
# Test getting files by status
cil_get_files_by_status("1-selected", "c733088c-7c69-43bd-aeb3-24fca39c80de")

# Test updating file status
cil_update_file_status("c733088c-7c69-43bd-aeb3-24fca39c80de", ".framework/cli/commands/agents.ts", "2-chunked")

# Test pipeline progress
cil_get_pipeline_progress("c733088c-7c69-43bd-aeb3-24fca39c80de")
```

### **2. Start Step 4: Chunking**
```bash
# User asks Devin to chunk selected files
"Chunk selected files"

# Devin will:
# 1. Get files with status "1-selected"
# 2. Strip all comments, apply fresh CIL markers
# 3. Update status to "2-chunked"
# 4. Save files with new markers
```

### **3. Continue Pipeline Steps**
```bash
# Step 5: First-pass documentation
"Run first-pass documentation"

# Step 6: First-pass embedding
"Embed first-pass chunks"

# Step 8: Second-pass documentation
"Run second-pass documentation"

# Step 9: Second-pass embedding
"Embed second-pass chunks"
```

---

## 🔧 **MCP Tools Available**

### **Status Management:**
- `cil_get_files_by_status(project_id, status)` - Get files at specific step
- `cil_update_file_status(project_id, file_path, status)` - Update file progress

### **Processing Tools:**
- `cil_store_chunks(project_id, file_path, pass)` - Parse markers, create DB records
- `cil_generate_embeddings(project_id, file_path, vectors, pass)` - Multi-vector generation
- `cil_create_mappings(project_id, file_path, pass)` - Relationship mapping

### **Progress Tracking:**
- `cil_get_pipeline_progress(project_id)` - Overall pipeline status
- `cil_list_projects()` - Enhanced with pipeline data

---

## 🎨 **UI Implementation Requirements**

### **Step Dashboard:**
- 10-step visual progress indicator
- Per-file status tracking
- Interactive step controls
- Devin instructions in hover tooltips

### **File Tree:**
- Multi-select and directory selection
- Status badges for each file
- Clean, simplified interface
- Bulk processing capabilities

### **Project Fields:**
- Complete project metadata
- File counts per status
- Processing statistics
- Collapsible design

---

## 🎯 **Next Steps**

### **Immediate:**
1. **Restart CIL MCP Server** to pick up new tools
2. **Test MCP Tools** to ensure functionality
3. **Start Step 4** with selected files

### **Short-term:**
1. **Implement UI Updates** for 10-step pipeline
2. **Add Step Controls** with Devin instructions
3. **Create File Tree** with status tracking

### **Long-term:**
1. **Implement Multi-Vector Embeddings** (9 vector types)
2. **Add RAG Enhancement** for second-pass documentation
3. **Create Relationship Mapping** for blast radius analysis

---

## 📊 **Expected Results**

### **After Step 4 (Chunking):**
- Files with clean CIL markers
- 100% line coverage
- Stable chunk IDs
- Status: "2-chunked"

### **After Step 5 (First-Pass):**
- Single-file context documentation
- Standardized templates
- First-pass confidence scores
- Status: "3-first-pass-complete"

### **After Step 9 (Second-Pass):**
- Multi-file context documentation
- RAG-enriched content
- 9 specialized vectors
- Status: "7-second-pass-embedded"

---

## 🎉 **Success Metrics**

### **Quality Metrics:**
- 100% line coverage
- All required documentation fields
- Confidence scores > 0.90
- No validation errors

### **Process Metrics:**
- Files can be at different stages
- Incremental processing working
- Status tracking accurate
- Step progression smooth

### **Intelligence Metrics:**
- Multi-vector embeddings generated
- RAG enrichment successful
- Relationship mapping complete
- Search capabilities enhanced

The CIL pipeline infrastructure is now complete and ready for full implementation! 🚀