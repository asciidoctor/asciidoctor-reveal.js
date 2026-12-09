// Port of lib/asciidoctor_revealjs/highlightjs.rb
//
// Overrides the built-in highlight.js syntax highlighter so that source blocks
// are tailored for reveal.js' highlight plugin (client-side highlighting,
// data-noescape, data-line-numbers, monokai theme, plugin docinfo).

import { readFileSync } from 'node:fs'
import { SyntaxHighlighter, SyntaxHighlighterBase } from 'asciidoctor'

// REMIND: we cannot use Highlight.js 11+ because unescaped HTML support has been
// removed (https://github.com/highlightjs/highlight.js/issues/2889). We use
// unescaped HTML in source blocks for callouts.
const HIGHLIGHT_JS_VERSION = '10.7.3'

// Captured before `register()` ever overrides the 'highlightjs' entry, so this
// always resolves to Asciidoctor.js' own built-in adapter regardless of
// registration order.
const BuiltinHighlightJsAdapter = SyntaxHighlighter._defaultRegistry.highlightjs

// reveal.js highlight plugin source (bundled highlight.js code removed so the
// latest version can be loaded from a CDN). Kept verbatim in a data file shared
// with the Ruby implementation (see data/highlight-plugin.js).
const HIGHLIGHT_PLUGIN_SOURCE = readFileSync(new URL('../../data/highlight-plugin.js', import.meta.url), 'utf8')

export default class HighlightJsAdapter extends SyntaxHighlighterBase {
  // Registering under the 'highlightjs'/'highlight.js' name overrides the built-in
  // highlight.js syntax highlighter for every backend, not just revealjs - the
  // SyntaxHighlighter registry has no notion of "per backend". Delegate to the
  // built-in adapter for any other backend, so this converter's reveal.js-specific
  // markup (data-line-numbers, data-noescape, the reveal.js highlight plugin
  // docinfo) only shows up when actually converting to revealjs. See #489.
  constructor (name, backend = 'html5', opts = {}) {
    super(name, backend, opts)
    this.name = 'highlightjs'
    this._preClass = 'highlightjs'
    if (backend !== 'revealjs' && backend !== 'reveal.js') this.delegate = new BuiltinHighlightJsAdapter(name, backend, opts)
  }

  // Convert between highlight notation formats. In addition to Asciidoctor's
  // linenum converter, we support reveal.js step-by-step highlights (split with
  // the | character). For example, "1..3|6,7" becomes "1,2,3|6,7".
  //
  // The reveal.js highlight plugin selects the lines to highlight by position in
  // the block, whereas the highlight attribute refers to the line numbers that
  // are shown (as in Asciidoctor core). When the numbering does not start at 1,
  // core shifts the line numbers back to positions. See #629.
  async _convertHighlightToRevealjs (node, startLineNumber) {
    const content = await node.content()
    return node.getAttribute('highlight').split('|').map((linenums) => node.resolveLinesToHighlight(content, linenums, startLineNumber).join(',')).join('|')
  }

  // The number of the first line of the block, when the start attribute sets it
  // to something else than the default (1).
  _startLineNumber (node) {
    const start = parseInt(node.getAttribute('start'), 10)
    return start > 1 ? start : undefined
  }

  // The reveal.js highlight plugin turns every highlight step after the first one
  // into a fragment, and only keeps these fragments in sequence with the other
  // fragments of the slide when the <code> element carries a data-fragment-index.
  // The converter puts the index of the block (step or data-fragment-index
  // attribute) on the enclosing listing block, which the plugin does not look at.
  // The first highlight step is shown together with the block, so the following
  // ones start at the next index. See #625.
  _fragmentIndexOfNextHighlightStep (node) {
    const index = node.getAttribute('step') ?? node.getAttribute('data-fragment-index')
    return /^\d+$/.test(String(index)) ? Number(index) + 1 : undefined
  }

  async format (node, lang, opts) {
    if (this.delegate) return this.delegate.format(node, lang, opts)

    let lineNumbers
    let fragmentIndex
    // NOTE: the Ruby parser also exposes a `linenums` attribute for source blocks;
    // Asciidoctor.js only sets the `linenums` option, so check both.
    const startLineNumber = this._startLineNumber(node)
    if (node.hasAttribute('highlight')) {
      lineNumbers = await this._convertHighlightToRevealjs(node, startLineNumber)
      if (lineNumbers.includes('|')) fragmentIndex = this._fragmentIndexOfNextHighlightStep(node)
    } else if (node.hasAttribute('linenums') || node.hasOption('linenums')) lineNumbers = ''
    const transform = (pre, code) => {
      code.class = `language-${lang || 'none'} hljs`
      code['data-noescape'] = true
      const id = node.getAttribute('data-id')
      if (id != null) pre['data-id'] = id
      if (node.hasOption('trim')) code['data-trim'] = ''
      if (lineNumbers !== undefined) code['data-line-numbers'] = lineNumbers
      if (fragmentIndex !== undefined) code['data-fragment-index'] = fragmentIndex
      // read by highlightjs-line-numbers.js (bundled in the reveal.js highlight plugin)
      if (lineNumbers !== undefined && startLineNumber !== undefined) code['data-ln-start-from'] = startLineNumber
    }
    return super.format(node, lang, { ...opts, transform })
  }

  hasDocinfo (location) {
    if (this.delegate) return this.delegate.hasDocinfo(location)

    return location === 'footer'
  }

  docinfo (location, doc, opts) {
    if (this.delegate) return this.delegate.docinfo(location, doc, opts)

    const revealjsdir = doc.getAttribute('revealjsdir', 'node_modules/reveal.js')
    const themeHref = doc.hasAttribute('highlightjs-theme')
      ? doc.getAttribute('highlightjs-theme')
      : `${revealjsdir}/dist/plugin/highlight/monokai.css`
    const baseUrl = doc.getAttribute('highlightjsdir', `${opts.cdn_base_url}/highlight.js/${HIGHLIGHT_JS_VERSION}`)
    const languages = doc.hasAttribute('highlightjs-languages')
      ? doc.getAttribute('highlightjs-languages').split(',').map((lang) => `<script src="${baseUrl}/languages/${lang.replace(/^\s+/, '')}.min.js"></script>\n`).join('')
      : ''
    return `<link rel="stylesheet" href="${themeHref}"${opts.self_closing_tag_slash}>
<script src="${baseUrl}/highlight.min.js"></script>
${languages}
<script>
hljs.configure({
  ignoreUnescapedHTML: true,
});
${HIGHLIGHT_PLUGIN_SOURCE}
</script>`
  }
}
