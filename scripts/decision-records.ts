// Monorepo-only re-export of the decision-record validator.
// custom/ must not import .framework/ paths directly (boundary check 2b), and
// root scripts/ sit outside both sides of that check — this lets the custom
// decision-record test share the framework validator.
export * from '../.framework/cli/lib/decision-records.ts'
