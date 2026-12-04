import React, { Suspense } from 'react'
import { DynamicIcon, type IconName } from 'lucide-react/dynamic'
import { Box } from 'lucide-react'

/**
 * Converts a PascalCase icon name (as stored in design_schema.icon and app
 * configs, e.g. "ArrowLeft", "CheckCircle", "Box") to the kebab-case name the
 * lucide dynamicIconImports map uses ("arrow-left", "check-circle", "box").
 */
function toIconName(pascalName: string): IconName {
  const kebab = pascalName
    .replace(/([A-Z])/g, (m, g, i) => (i > 0 ? '-' : '') + g.toLowerCase())
  // If the name doesn't resolve to a known icon, fall back to 'box'.
  return (kebab in (dynamicIconImports as any)) ? kebab as IconName : 'box' as IconName
}

// dynamicIconImports is the underlying map — used to test name validity before
// passing to DynamicIcon so we can supply our own fallback instead of a thrown error.
import dynamicIconImports from 'lucide-react/dynamicIconImports'

interface DynamicLucideIconProps {
  /** PascalCase icon name from design_schema.icon (e.g. "ArrowLeft", "Box") */
  name: string
  className?: string
}

/**
 * Renders a Lucide icon by name without pulling in the full icon barrel.
 * Uses lucide-react/dynamic — each icon is lazily imported on first use.
 * Unknown names fall back to Box.
 *
 * NEVER replace this with `import * as Icons from 'lucide-react'` — the
 * barrel import ships all 5,386 icons (~890 KB) and defeats tree-shaking.
 * See docs/agents/performance.md Anti-pattern 2.
 */
export function DynamicLucideIcon({ name, className }: DynamicLucideIconProps) {
  return (
    <Suspense fallback={<Box className={className} />}>
      <DynamicIcon
        name={toIconName(name)}
        fallback={() => <Box className={className} />}
        className={className}
      />
    </Suspense>
  )
}
