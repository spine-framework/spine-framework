// Monorepo-only re-export of the shared migration-reference lint helpers.
// custom/ must not import .framework/ paths directly (boundary check 2b), and
// root scripts/ sit outside both sides of that check — this lets the custom
// migration lint share the framework extractor.
export * from '../.framework/cli/lib/migration-refs.ts'
