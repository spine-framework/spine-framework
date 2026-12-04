
import DOMPurify from 'dompurify'
import { marked } from 'marked'


function toSafeHtml(raw: string | undefined): string {
  const source = (raw ?? '').trim()
  if (!source) return '<p class="text-slate-400 italic">—</p>'
  const likelyHtml = /<\/?(?:h[1-6]|p|div|ul|ol|li|pre|code|br|span|strong|em|a|table|tr|td|th|thead|tbody|blockquote)\b/i.test(source)
  const html = likelyHtml ? source : (marked.parse(source, { async: false }) as string)
  return DOMPurify.sanitize(html)
}


/**
 * Read-only rich-text display. Sanitizes before injecting: `value` may be
 * rich-text HTML or legacy markdown stored in records, and must never
 * execute scripts/handlers for readers (stored-XSS defense).
 *
 * Only ever imported through React.lazy() — marked + DOMPurify are ~190 KB
 * and must stay out of the entry bundle.
 */
export function SafeHtml({ value, className }: { value: string | undefined, className?: string }) {
  return (
    <div
      className={className}
      dangerouslySetInnerHTML={{ __html: toSafeHtml(value) }}
    />
  )
}
