---
describes:
  commit: e271544
  version: "0.6.1"
  note: "CIL-era docs archived at 0.6.1; CIL retired by migration 079"
---

-- CIL Database Schema for Multi-Vector Strategy

-- Embeddings table for multi-vector storage
CREATE TABLE IF NOT EXISTS embeddings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  chunk_id UUID REFERENCES items(id) ON DELETE CASCADE,
  vector_type VARCHAR(50) NOT NULL, -- 'code', 'documentation', 'hybrid', 'context', 'implementation_pattern', 'configuration', 'user_journey', 'feature_relationship', 'blast_radius'
  embedding VECTOR(1536), -- OpenAI embedding dimension
  content TEXT NOT NULL,
  model VARCHAR(100) NOT NULL DEFAULT 'text-embedding-ada-002',
  pass VARCHAR(10) NOT NULL, -- 'first' or 'second'
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_embeddings_chunk_id ON embeddings(chunk_id);
CREATE INDEX IF NOT EXISTS idx_embeddings_vector_type ON embeddings(vector_type);
CREATE INDEX IF NOT EXISTS idx_embeddings_pass ON embeddings(pass);

-- Update items table to track embeddings
ALTER TABLE items 
ADD COLUMN IF NOT EXISTS embedding_ids UUID[] DEFAULT '{}',
ADD COLUMN IF NOT EXISTS embedding_types VARCHAR(100)[] DEFAULT '{}',
ADD COLUMN IF NOT EXISTS last_embedding_pass VARCHAR(10),
ADD COLUMN IF NOT EXISTS embedding_updated_at TIMESTAMP;

-- Enhanced file_statuses structure in project records
-- This will be stored in the data JSON field of project items
-- Example structure:
-- {
--   "file_statuses": {
--     "path/to/file.ts": "2-chunked",
--     "path/to/file.ts_updated": "2026-07-05T23:00:00Z"
--   },
--   "selected_paths": ["path/to/file.ts", "path/to/other.ts"]
-- }

-- Link types for relationship mapping
INSERT INTO link_types (id, name, description, direction) VALUES 
('calls', 'calls', 'Function calls another function', 'direct'),
('imports', 'imports', 'File imports another module', 'direct'),
('requires', 'requires', 'Module requires another module', 'direct'),
('parent-child', 'parent-child', 'Parent-child chunk relationship', 'direct')
ON CONFLICT (id) DO NOTHING;

-- Views for common queries
CREATE OR REPLACE VIEW chunk_embeddings AS
SELECT 
  i.id as chunk_id,
  i.title as chunk_name,
  i.data->>'file_path' as file_path,
  i.data->>'chunk_type' as chunk_type,
  i.data->>'generation_pass' as generation_pass,
  e.vector_type,
  e.model,
  e.pass as embedding_pass,
  e.created_at as embedding_created_at
FROM items i
LEFT JOIN embeddings e ON i.id = e.chunk_id
WHERE i.data->>'kb_type' = 'cil_chunk' AND i.is_active = true;

CREATE OR REPLACE VIEW pipeline_status AS
SELECT 
  p.id as project_id,
  p.title as project_name,
  p.data->>'repo_path' as repo_path,
  COUNT(DISTINCT CASE WHEN fs.key LIKE '%_selected' AND fs.value = '1-selected' THEN fs.key END) as selected_count,
  COUNT(DISTINCT CASE WHEN fs.value = '2-chunked' THEN fs.key END) as chunked_count,
  COUNT(DISTINCT CASE WHEN fs.value = '3-first-pass-complete' THEN fs.key END) as first_pass_count,
  COUNT(DISTINCT CASE WHEN fs.value = '4-first-pass-embedded' THEN fs.key END) as first_embedded_count,
  COUNT(DISTINCT CASE WHEN fs.value = '5-first-pass-mapped' THEN fs.key END) as first_mapped_count,
  COUNT(DISTINCT CASE WHEN fs.value = '6-second-pass-complete' THEN fs.key END) as second_pass_count,
  COUNT(DISTINCT CASE WHEN fs.value = '7-second-pass-embedded' THEN fs.key END) as second_embedded_count,
  COUNT(DISTINCT CASE WHEN fs.value = '8-second-pass-mapped' THEN fs.key END) as second_mapped_count
FROM items p
LEFT JOIN LATERAL jsonb_each_text(p.data->'file_statuses') fs ON true
WHERE p.data->>'kb_type' = 'cil_project' AND p.is_active = true
GROUP BY p.id, p.title, p.data->>'repo_path';