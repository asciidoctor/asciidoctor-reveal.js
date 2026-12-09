# Changelog

This document provides a high-level view of the changes introduced in Asciidoctor reveal.js by release.
For a detailed view of what has changed, refer to the [commit history](https://github.com/asciidoctor/asciidoctor-reveal.js/commits/main) on GitHub.

## main (unreleased)

### Bug Fixes

  * Reveal the step-by-step highlights of a source block in sync with the other fragments of the slide again when the block has a `step` or `data-fragment-index` attribute, as in 5.2 (#625)
  * Honor the `start` attribute on a source block with line numbers when using Highlight.js (mapped to `data-ln-start-from` on the `<code>` element); the `highlight` attribute now refers to the line numbers that are shown, as in Asciidoctor (#629)

### Documentation

  * Document the `linenums` option and the `start` and `highlight` attributes of source blocks, including step-by-step highlights, on `syntax-highlighting.adoc` (#629)
  * Document the `background-gradient` section attribute (mapped to reveal.js' `data-background-gradient`); it was already supported (Ruby and JS converters) but missing from `background.adoc` (#623)
  * Explain on `background.adoc` that a background set with a role only covers the slide's content, how to set a full-screen background from CSS with a slide state (`.reveal-viewport.<state>`), and that a CSS gradient must be set with `background-image` (or `background`), not `background-color` (#623)
  * Explain on `state.adoc` and `roles.adoc` that a role styles the slide's `<section>` (its content) whereas a state is also added as a class on the viewport (the whole screen) (#623)

## 6.0.1 (2026-11-05)

### Bug Fixes

  * Restore `lib/asciidoctor-revealjs.rb` so that `require 'asciidoctor-revealjs'` (the gem name) works again, as it did up to 5.x; 6.0.0 renamed the file to `lib/asciidoctor_revealjs.rb`, which broke AsciidoctorJ and `asciidoctor -r asciidoctor-revealjs`; both names can now be required

## 6.0.0 (2026-11-02)

First stable release of the 6.0 line. It also includes the changes listed under 6.0.0-beta.1 and 6.0.0-beta.2, including breaking changes: see the [changelog](https://github.com/asciidoctor/asciidoctor-reveal.js/blob/main/CHANGELOG.md) and the [migration guide](https://docs.asciidoctor.org/reveal.js-converter/latest/converter/migrating-to-v6/).

### Enhancements

  * Update to reveal.js 6.0.2

### Bug Fixes

  * Apply the background color set with `{set:cellbgcolor:...}` in the text of a table cell in the JavaScript converter, like the Ruby converter; the attribute is set when Asciidoctor.js parses the document, so the converter found it unset and the cells had no background color; it now reads the value from `Table.Cell#getBackgroundColor()`, which also covers AsciiDoc (`a|`) cells and requires Asciidoctor.js 4.2.1
  * Number the footnotes of a slide in document order in the JavaScript converter, like the Ruby converter; a footnote in a list item or table cell was numbered ahead of the footnotes in the paragraphs above it, and a footnote defined above a reference in a list item or table cell was listed with its id instead of its text
  * Fix the Ruby converter failing with `undefined method 'nil_or_empty?' for :arabic:Symbol` on an ordered list whose style is derived from its marker (e.g., `1.`, `a.` or `i)`), and emit the `type` attribute on these lists like the JS converter does
  * Number the footnotes outside of a slide (embedded document, deck without sections, preamble) and in AsciiDoc table cells in document order in the JavaScript converter, like the Ruby converter; the footnotes listed at the end of an embedded document no longer leak Asciidoctor.js core placeholders (e.g., `_footnote_\x01\x01fn:0\x01\x01`) or duplicate numbers, and a footnote in an AsciiDoc table cell is now listed on its slide
  * Fix the order of the footnotes listed at the end of an embedded document in the JavaScript converter when footnotes precede the first slide; they were numbered after the footnotes of the slides, so the list didn't follow the document order
  * Fix a memory leak in the JavaScript converter: the footnote state was kept in module-level maps, so every converted document stayed in memory; it is now attached to the document and released with it

### Build

  * Pin Node.js and Ruby with mise (`mise.toml`) instead of Volta and `.ruby-version`, and use these versions in the GitHub Actions workflows
  * Bump `actions/upload-artifact` to v7 and `actions/download-artifact` to v8
  * Merge `CHANGELOG.md` with Git's `union` merge driver (`.gitattributes`), so a local merge or rebase keeps the entries of both sides instead of stopping on a conflict
  * Publish a final release from `main` to npm under the `latest` dist-tag instead of `testing`, which is now only used for prereleases (e.g. `6.0.0-beta.2`)
  * Bump the Asciidoctor.js development dependency to 4.2.1 and raise the minimum supported version accordingly; the peer dependency range is now `>=4.2.1 <5.0.0`
  * Package `CHANGELOG.md` in the RubyGem (the gemspec looked for a nonexistent `CHANGELOG.adoc`) and remove the nonexistent `HACKING.adoc` from its `extra_rdoc_files`

## 6.0.0-beta.2 (2026-07-30)

### Bug Fixes

  * Fix the `Release` GitHub Actions workflow failing on `npm publish` for prerelease versions (npm requires an explicit `--tag` for those); the npm dist-tag is now derived from the branch the release is run from — `testing` from `main`, `latest-<major>-<minor>` (e.g. `latest-5-2`) from a maintenance branch like `5.2.x` — and the workflow now checks out and pushes back to that branch instead of always assuming `main`, so releasing from a maintenance branch works too

## 6.0.0-beta.1 (2026-07-30)

### Breaking Changes

  * Redefine docinfo `header`/`footer` to match every other Asciidoctor converter (first/last child of `<body>`) instead of first/last child of `.slides`; the previous meaning is still available under its own name, `slides-header`/`slides-footer`. Also fixes the unsuffixed, generic `docinfo-footer.html` leaking into `revealjs` output at the (now redefined) `footer` position — only the backend-suffixed `docinfo-footer-revealjs.html` is read there. Adds two entirely new per-slide locations, `slide-header`/`slide-footer`, injected into every slide (horizontal and vertical). See the [migration guide](https://docs.asciidoctor.org/reveal.js-converter/latest/converter/migrating-to-v6/) and the [docinfo page](https://docs.asciidoctor.org/reveal.js-converter/latest/converter/docinfo/) (#466, #510, #364, #489)

### Enhancements

  * Regroup the asciidoc-converter-testkit corpus under `test/converter-testkit/` (`fixtures/standalone/`, `expected/generic/`, `expected/standalone/`, moved from `test/fixtures/standalone/`, `test/expected-testkit/`, `test/expected/standalone/`), so everything belonging to that corpus is identifiable at a glance instead of living directly under `test/` alongside the unrelated Ruby unit tests
  * Add Aurora, a token-based custom theme, shipped as part of both the npm package and the RubyGem under `data/themes/aurora.css` (and a light variant, `data/themes/aurora-light.css`, that changes nothing but tokens), plus four example decks in `examples/aurora-theme/` (technical workshop, literary anthology, educational mini-course, business review) exercising it across a broad mix of AsciiDoc/reveal.js features (code with line numbers and progressive highlight steps, auto-animate, columns, collapsible blocks, verse/quote, footnotes, background roles); every color/font/radius is a CSS custom property, so the theme can be restyled by overriding tokens instead of editing rules — see `examples/aurora-theme/README.adoc`
  * Upgrade to reveal.js 6.0.1
  * Image and video lightbox: add `data-preview-image`/`data-preview-video` (with optional `data-preview-fit`) to an image to open it full screen
  * Reimplement the converter in pure Ruby (drop the `asciidoctor-templates-compiler` Slim templates)
  * Port the converter to native Asciidoctor.js 4.0 (Node 20+, async convert handlers, validated byte-for-byte against the Ruby converter)
  * Update Asciidoctor to 4.0 (stable) and drop the workarounds that are no longer needed; the peer dependency range is now `>=4.0.0 <5.0.0`, with no more alpha caveat
  * Style unstyled lists (`[unstyled]`/`[none]`/`[no-bullet]`/`[unnumbered]`) the same way `asciidoctor-default.css` does (no bullet, no left margin); the converter already emitted `<ul class="unstyled">` for these correctly, but nothing in the bundled stylesheet gave that class any effect (#77)
  * Add a `rowstep` option for tables (Ruby and JS converters); `step` already applied `fragment` to the whole `<table>` at once, but there was no way to reveal a table's body rows one at a time — `rowstep` applies `fragment` to each body row individually instead, leaving the header row always visible (#493)
  * Support collapsible blocks (`[%collapsible]` on an example block, Ruby and JS converters); this rendered as a regular `.exampleblock` `<div>` instead of Asciidoctor's own html5 converter's `<details>`/`<summary>`, since this converter always used its own example block rendering regardless of the `collapsible`/`open` options — also ships the `asciidoctor-default.css` `<details>`/`<summary>` styling, since reveal.js has none of its own (#484)

### Bug Fixes

  * Stop wrapping an open block's content in a `.content` div when it has one of reveal.js's `r-stack`/`r-hstack`/`r-vstack` layout roles (Ruby and JS converters); those utilities style their *direct* children (e.g. `.r-stack > *` for stacking elements on top of each other), so the `.content` wrapper put everything one level too deep for reveal.js's CSS to reach, leaving e.g. `[.r-stack]`-wrapped images stacked vertically like normal content instead of on top of each other (#520)
  * Style block quote/verse attribution (right/left-aligned, distinct italic size) the same way `asciidoctor-default.css` does; reveal.js's own core CSS sets `.reveal .slides { text-align: center }`, which otherwise centered the attribution and left it visually identical to the quoted text, since this converter didn't ship any `.quoteblock`/`.verseblock` CSS of its own (#506)
  * Scope the `highlightjs`/`highlight.js` syntax highlighter override to the `revealjs`/`reveal.js` backend (Ruby and JS converters); registering it replaces the built-in highlight.js syntax highlighter process-wide (the `SyntaxHighlighter` registry has no notion of "per backend"), so simply requiring this converter used to change how *any* backend rendered `:source-highlighter: highlightjs` source blocks — e.g. adding `data-noescape`/`data-line-numbers` and the reveal.js highlight plugin docinfo to plain `html5` output. Delegates to Asciidoctor's own built-in adapter whenever the backend isn't revealjs, so requiring this converter alongside others is now a no-op for them (#489)
  * Omit titleless slides (`== !`) from the table of contents (`toc::[]`/`:toc:`), Ruby and JS converters; `convert_outline` had no notion of the `!`-means-titleless convention `convert_section` already uses to hide a slide's `<h2>`, so a titleless slide showed up in the ToC as a literal, unclickable-looking "!" entry (#236)
  * Support `:title-slide-background-gradient:` (Ruby and JS converters); every other `title-slide-background-*` attribute (`color`, `image`, `video`, `size`, `repeat`, `position`, `opacity`, `iframe`, `transition`) was already carried over to the title slide's `data-background-*` attributes, but `gradient` was missing from that list, even though the equivalent `background-gradient` attribute already works on regular sections (#514)
  * Wrap the document title in a proper title-slide `<section>` for embedded conversion (`--no-header-footer` with `showtitle`), instead of a bare `<h1>` rendered outside any slide (Ruby and JS converters); the stray `<h1>` broke the reveal.js slide model when the embedded fragment was included as-is on a page (e.g. via a static site generator), and had no reason to differ from the standalone title slide (#270)
  * Fix syntax colouring getting corrupted (duplicated, nested `<span>`s producing washed-out/uncoloured code) whenever `[source,...,highlight=...]` or `%linenums` triggers reveal.js's line-numbers plugin, with `:source-highlighter: highlightjs` (Ruby and JS converters); the docinfo footer script called `hljs.configure({ ignoreUnescapedHTML: true })` *after* registering the reveal.js `highlight` plugin, but that plugin highlights every code block as soon as it registers itself (`Reveal.initialize()` is already running by the time this footer script executes), so every block got highlighted once with the wrong hljs config before the correct config was ever applied; moved `hljs.configure()` before the plugin registers, and dropped the redundant `hljs.highlightAll()` call the plugin's own `highlightOnLoad` already made unnecessary (#525)
  * Set the `muted` attribute on local `video::` blocks with the `muted` option (Ruby and JS converters); `options="autoplay,muted"` autoplayed but never actually muted the `<video>` element, since `muted` was the only playback option (`autoplay`, `controls`, `loop`) not carried over to the generated tag — matching Asciidoctor's own html5 converter, which already sets it (#523)
  * Honor the `:notitle:` document attribute (Ruby and JS converters); `convert_document` always rendered the title slide whenever the document had a header, regardless of `:notitle:` — every other title-related check (`[%notitle]` on a section, the embedded converter's own `<h1>`) already respected it, only the title slide dispatch didn't (#535)
  * Fix checklist checkboxes being invisible when `:icons: font` is set (Ruby and JS converters); the checked/unchecked markers used the Font Awesome 3 class names (`icon-check`/`icon-check-empty`), which don't exist in Font Awesome 4/5/6 — replaced with the same `fa fa-check-square-o`/`fa fa-square-o` classes Asciidoctor's own html5 converter uses (#526)
  * Resync the embedded highlight.js plugin (`data/highlight-plugin.js`) with reveal.js 6.0.1; it was still the 4.1.2 version, which threw a `ReferenceError` (undefined `Plugin`) whenever a code block had more than one highlight step
  * Remove the dead `convert_stretch_nested_elements` method in the Ruby converter, which called a non-existent `RevealJsOptions.stretch_nested_elements_script` method; it was never dispatched (no node has the `stretch_nested_elements` node name), so the bug was latent
  * Fix the `asciidoctor-revealjs` Ruby CLI, which crashed with `LoadError: cannot load such file -- asciidoctor-revealjs` on every invocation; it required the hyphenated `asciidoctor-revealjs` instead of the actual `asciidoctor_revealjs` file/gem name
  * Remove dead `convert_ruler`/`convert_notes` (Ruby) and `convert_stretch_nested_elements` (JS) converter methods; none of them are ever dispatched (no Asciidoctor node has a `ruler`, `notes`, or `stretch_nested_elements` node name), so they were unreachable leftovers from the pure-Ruby/Asciidoctor.js ports
  * Remove the same dead `convert_ruler`/`convert_notes` methods from the JS converter; the previous cleanup's own commit message described removing them from both converters, but only the Ruby side was actually touched, leaving an unreachable duplicate in `converter.js`
  * Fix a footnote losing its content entirely in the JS converter (only its numbered marker survived) when placed inside a level 3+ subsection (`====` or deeper), which renders inline instead of as its own `<section>`; footnotes were bucketed by the nearest enclosing `Section` node regardless of level, so one bucketed against a level 3+ heading was stored but never read back, since only the actual slide-level section (level 1/2) flushes the `.footnotes` div
  * Fix the JS converter emitting a literal `<a href="undefined">` around an inline SVG (`image::foo.svg[opts=inline,link=self]`); an inline SVG never resolves a `src` for the `link=self` shorthand to fall back to, and the JS `imgLink` had no guard for that case (unlike the Ruby converter, which leaves the image unwrapped)
  * Align the `<summary>` disclosure triangle with its text in collapsible blocks (`[%collapsible]`); `display: block` stacked the marker above the summary text instead of beside it, since `<summary>`'s default `display: list-item` (which lays the marker inline with the content) was overridden without replacing that behavior — now `display: flex` with `padding-left`
  * Fix 3 JS converter parity gaps surfaced by the asciidoc-testkit corpus: the `icon:` macro rendered as literal `[name]` text instead of `<img>` whenever `:icons:` was set with no value (`''` is falsy in JS but truthy in Ruby, so a plain truthiness check on the attribute's value took the wrong branch); a bibliography anchor with no custom reftext (`[[[id]]]`) rendered its bracketed placeholder as `[null]` instead of `[]` (JS template literals stringify `null`, Ruby's `nil.to_s` doesn't); and a `footnoteref:` reused outside any `<section>` (embedded conversion, or content before the first slide) always got renumbered to 1 instead of reusing its original number, because the per-slide dedupe cache was never written in that case

### Documentation

  * Document collapsible example blocks (`[%collapsible]`, `[%collapsible%open]`, custom summary via the block title); the feature (#484) shipped with no corresponding syntax doc page
  * Fix `hacking.adoc`'s "Manual Tests" section, which described a `test/doctest` workflow (`rake doctest::generate`) removed when the project switched to asciidoc-testkit; it now points at `test/fixtures/standalone/` and `rake examples:convert`, matching the rest of the page
  * Document the `revealjs_minscale`/`revealjs_maxscale` options and the opt-in `revealjs_plugin_search` plugin toggle; all three were already implemented (Ruby and JS converters) but missing from `revealjs-options.adoc`/`revealjs-plugins.adoc`
  * Clarify `compatibility-matrix.adoc`: the `6.x` row already describes the in-development `main` branch, which may still report an older `-dev` version number before that release is tagged
  * Document the `text-left`/`text-right`/`text-center`/`text-justify` and `small` roles on `roles.adoc`; both were already supported (`data/compatibility.css`, Ruby and JS converters) but missing from the "list of supported roles"
  * List `contributing.adoc` in the site navigation (`project/nav.adoc`); the page existed and was linked from `README.adoc` but wasn't reachable from the docs nav menu
  * Document the `wrap` columns modifier (when to use it — content that shouldn't be shrunk, like images — and why adding it to a row of ordinary text columns usually produces the *opposite* of the default equal-width behavior); it was never mentioned on the Layout doc page, only usable by finding it in an example (#456)
  * Clarify that every piece of content on a `[.columns]` slide, including any introductory text before the columns themselves, must be wrapped in a `[.column]` block; content left unwrapped becomes a flex item of the row alongside the columns instead of spanning above them, which was a recurring point of confusion (#494)
  * Document how to generate diagrams (PlantUML, Mermaid, Graphviz, ...) with the `asciidoctor-kroki` extension, for both Ruby and JavaScript; no reveal.js-specific setup needed, it produces a regular image (#366)
  * Clarify the Custom Styles doc page: `:customcss:` (and its `asciidoctor-revealjs.css` fallback) names a file the converter only links to, it never generates it — you have to author it yourself; also add a `revealjs_theme` vs. `revealjs_customtheme` vs. `customcss` comparison (pick a built-in theme vs. replace the theme entirely vs. layer extra overrides on top) (#513, #133)
  * Fix the documented default highlight.js theme (`revealjs-options.adoc` said the built-in [path]_lib/css/zenburn.css_, a leftover from the pre-pure-Ruby Slim templates; the actual default is reveal.js's own bundled [path]_dist/plugin/highlight/monokai.css_)
  * Fix two dead links to example presentations (`revealjs-plugins.adoc`'s doc page pointed at a file that never existed at that path; the roles page had the same stale pattern) by linking every example a doc page cites through an Antora `attachment$` resource (`docs/modules/converter/attachments/`, symlinked to the actual file under `test/fixtures/standalone/`) instead of a hand-typed `examples/` path or GitHub blob URL

### Build

  * Stop committing the vendored `examples/Font-Awesome-6.7.2/` (~7MB) and `examples/reveal.js-plugins-4.6.0/` directories; fetch them on demand into the (gitignored) `examples/` directory instead, the same way `examples/reveal.js/` already is (`rake examples:assets`, now also copying `@fortawesome/fontawesome-free` from `node_modules`, plus a new `rake examples:assets:reveal-js-plugins` that fetches `reveal.js-plugins` via `npm pack` rather than a normal dependency, since that package lists `npm` itself as a dependency and would otherwise drag in npm's entire internal tooling tree — dozens of vulnerable transitive deps for a plugin package that never touches any of it at runtime)
  * Remove `test/templates_test.rb`, a leftover from the pre-pure-Ruby converter that referenced the now-deleted `templates/slim` and `test/output/slim` directories and was never run by `rake test`; drop the matching unused `require 'tilt'` in `test/test_helper.rb`
  * Add unit tests for `RevealJsOptions` and the `highlightjs` syntax highlighter adapter
  * Remove the `// .<case-name>`, `// :include:` and `// :header_footer:` comment lines from `test/fixtures/standalone/*.adoc`; these were asciidoctor-doctest directives (case name, xpath selector, standalone-conversion flag) left over from before the migration to asciidoc-testkit, which now gets the same information from each fixture's `.config.json` sidecar and isn't aware of these comments at all
  * Replace `bestikk-log` with plain `console` logging in the build tasks
  * Build the standalone CLI binaries with Node.js Single Executable Applications (SEA) instead of `pkg`, producing one binary per target (linux amd64, linux arm64, macOS arm64, win amd64) on native runners
  * Require Node.js 20+ (`engines`) and build the release artifacts on Node.js 22
  * Bump the Volta-pinned Node.js to 24.16.0
  * Improve the Renovate configuration for smaller, scheduled pull requests
  * Automate the release process via GitHub Actions, triggered from the Actions UI with a version input
  * Auto-discover the release demos (`examples/release-*`) when publishing the showcase site
  * Automate rolling the `## main (unreleased)` changelog section into a dated section and generating the GitHub release notes from it (`tasks/changelog.js`)
  * Restructure the release scripts as flat, unit-tested `tasks/version.js` and `tasks/changelog.js` (mirroring the asciidoctor.js `tasks/` layout), replacing the `tasks/release/` directory and its shared `common.js` helper; the `git commit`/`tag`/`push` commands now run directly from the workflow steps instead of through a JS `execSync` wrapper, and the `DRY_RUN` mode and printed "to complete" manual checklists are gone now that the workflow handles it (the remaining manual steps — starting the next dev cycle, maintenance branch, downstream pull requests — are documented in `hacking.adoc`)
  * Mark GitHub releases as pre-releases automatically for pre-release versions
  * Replace the archived `actions/create-release` and `actions/upload-release-asset` actions with the GitHub CLI
  * Bump `actions/checkout` and `actions/setup-node` to their latest versions
  * Fix `NoSuchMethodError` (`RubyFixnum.newFixnum`) in the JRuby test job by bumping JRuby from 9.4.2.0 to 9.4.14.0
  * Fix the TruffleRuby test job (psych 5.4.0 native build failure) by bumping TruffleRuby from 22.3.1 to 34.0.1
  * Replace the `asciidoctor-doctest` gem with [asciidoc-testkit](https://github.com/ggrossetie/asciidoc-testkit) (`asciidoc-testkit-cli` npm devDependency) as the fixture-testing tool: `rake testkit:test`/`testkit:update` run the bundled 37 generic AsciiDoc-construct families (`test/expected-testkit/<family>/<case>.html`, embedded conversion) plus the project's own `standalone` family (`test/expected/standalone/<case>.html`, standalone conversion, narrowed to the relevant fragment via each case's `<name>.config.json` `select` sidecar instead of the old xpath `:include:` comment). `test/fixtures/` holds the input side (matching asciidoc-testkit's own `--fixtures` flag); `test/expected(-testkit)/` holds the expected output, deliberately not also named "fixtures". Dropping `asciidoctor-doctest` also drops its `nokogiri` dependency, which had pinned Windows CI to Ruby 3.2
  * Reorganize `examples/`: split it into `release-notes/` (the release showcase demos, still published to the Netlify demos site) and `test/fixtures/standalone/` (everything else) — the latter doubles as a browsable gallery of real presentations and as the asciidoc-testkit `standalone` family (cases that only exist to pin down a specific behavior — docinfo, slide numbers, syntax highlighters, ... — live there too now, there's no separate family for them anymore)
  * CI: run Windows on Ruby 3.4 like every other platform, and drop the `Configure Nokogiri installation` steps on Linux/macOS — both were only there for `asciidoctor-doctest`'s `nokogiri` dependency, gone now
  * Add `rake testkit:test:js` to run the same asciidoc-testkit corpus against the JS converter (`js/bin/asciidoctor-revealjs`) for a Ruby/JS parity check that also covers the 37 generic AsciiDoc-construct families, unlike `js/test/examples.test.js`, which only covers `test/fixtures/standalone/` and `release-notes/`
  * Wire `testkit:test:js` into CI, on the primary Linux/CRuby leg only (it exercises OS-independent Node.js code, so one platform is enough); the 2 permanent, documented gaps (`source-prettify`/`source-rouge`, third-party Ruby-only syntax highlighters never ported to the JS converter) are excluded via asciidoc-testkit's own `--ignore <family/name>:<reason>` flag instead of `continue-on-error: true`, so the job now fails on any other (real) regression instead of swallowing all of them
  * Fix 13 false-positive `standalone` family failures in `rake testkit:test:js`: `revealjsdir`'s default intentionally differs between the two converters (`reveal.js/` outside Node, `node_modules/reveal.js/` in a Node.js environment), but neither the Ruby nor the JS `testkit.rake` converter invocation overrode it, so every case's `<script src>`/`<link href>` differed for that reason alone, independent of any real parity gap. `JS_CONVERTER` now pins `-a revealjsdir=reveal.js@` (the `@` keeps it a soft default a document's own `:revealjsdir:` can still override, needed by `standalone/mathjax-cdn`) to match what `RUBY_CONVERTER` — and the expected fixtures it generated — already default to
  * Raise the asciidoc-testkit invocations' `--timeout` from the CLI's 10s default to 30s: each fixture case spawns a fresh `bundle exec asciidoctor` process (no persistent worker), and on JRuby/TruffleRuby the JVM startup alone can take several seconds — `standalone/source-rouge` (which also loads the `rouge` gem) was timing out on both in CI
  * Split `rake test` into `rake test:unit` (just the unit tests) plus the aggregate `rake test` (unit tests + the asciidoc-testkit corpus); CI now runs only `test:unit` on the JRuby/TruffleRuby legs, which turned a ~2 minute job into 10+ minutes there — those legs exist to catch Ruby-implementation compat bugs, not to re-validate fixture content, which the CRuby legs already do exhaustively
  * Add a `release_notes:{assets,convert,serve,publish}` rake namespace for `release-notes/` (renamed from `examples:*`/`examples:publish`), and repoint the remaining `examples:*` tasks, `tasks/examples.js` and the `.gitignore` build-artifact rules at `test/fixtures/standalone/`; factor the shared asset-copy/static-server logic used by both namespaces into `tasks/lib/rake_assets.rb`
  * CI: run only `test:unit` (skipping the asciidoc-testkit corpus) and skip `examples:convert`/`release_notes:convert` on the `windows-latest` leg; process-spawn overhead on Windows made it by far the slowest job in the matrix, and both checks are already covered exhaustively by the Ubuntu/CRuby leg
  * Bump `asciidoc-testkit-cli` to `asciidoc-converter-testkit-cli` 0.1.4; the tool was renamed upstream to [asciidoc-converter-testkit](https://github.com/ggrossetie/asciidoc-converter-testkit) (same invocation contract, `node_modules/.bin/asciidoc-testkit` is now `node_modules/.bin/asciidoc-converter-testkit`)

## 5.2.0 (2024-02-12)

### Enhancements

  * Iterating through callouts
  * Upgrade to pkg 5.8.1

### Bug Fixes

  * Fix data-fragment-index on code block (#532)

## 5.1.0 (2023-12-12)

### Enhancements

 * Upgrade to reveal.js 4.5.0

### Bug Fixes

 * Fix a compatibility issue between Opal and Asciidoctor.js 3.x by upgrading Opal to 1.7.3
 * Fix a compatibility issue with `asciidoctor-chart` by upgrading `asciidoctor-templates-compiler` to 0.7.0

## 5.0.1 (2023-06-24)

### Upgrade considerations

 * Plugin `marked` has been removed in reveal.js 4.0.0 and plugin `markdown` has been disabled.
   As a result, the `revealjs_plugin_markdown` and `revealjs_plugin_marked` attributes have no effect anymore.
 * `revealjs_plugins` and `revealjs_plugins_configuration` are replaced by [Docinfo files](https://docs.asciidoctor.org/asciidoctor/latest/docinfo/).

**Before**

_presentation.adoc_
```adoc
= Third-party Plugins
:revealjs_plugins: examples/revealjs-plugins.js
:revealjs_plugins_configuration: examples/revealjs-plugins-conf.js

// ...
```
_revealjs-plugin.js_
```js
{ src: 'revealjs-plugins/reveal.js-menu/menu.js' },
{ src: 'revealjs-plugins/chalkboard/chalkboard.js' }
```
_revealjs-plugin-conf.js_
```js
menu: {
  side: 'right',
  openButton: false
},
keyboard: {
  67: function() { RevealChalkboard.toggleNotesCanvas() },
  66: function() { RevealChalkboard.toggleChalkboard() }
},
```

**After**

_presentation.adoc_
```adoc
= Third-party Plugins
:docinfo: private

// ...
```

_presentation-docinfo-footer.html_
```html
<script src="revealjs-plugins/menu/menu.js"></script>
<link rel="stylesheet" href="revealjs-plugins/chalkboard/style.css">
<script src="revealjs-plugins/chalkboard/plugin.js"></script>
<script>
  Reveal.configure({
    menu: {
      side: 'right',
      openButton: false
    },
    keyboard: {
      67: function() { RevealChalkboard.toggleNotesCanvas() },
      66: function() { RevealChalkboard.toggleChalkboard() }
    }
  })
  Reveal.registerPlugin(RevealMenu)
  Reveal.registerPlugin(RevealChalkboard)
</script>
```

 * If you are using third party plugins (such as chalkboard), please upgrade to the latest version.

### Bug Fixes

 * Include Rouge stylesheet when `:source-highlighter: rouge is present and when there's a least one source block.
 * Fix quotation marks and apostrophes
 * Fix subscripts erroneously mapped to superscripts

### Enhancements

 * Upgrade to reveal.js 4.1.2 (#370)
 * Add support for the Auto-Animate feature (#439)
 * Add support for the built-in search plugin (#441)
   * You can enable this plugin using `:revealjs_plugin_search: enabled`.
 * Upgrade MathJax to version 3.2.0
 * Display all the authors (inclusing their email addresses)
 * Upgrade development dependencies
   * Bump `path-parse` from 1.0.6 to 1.0.7 in /test/js-babel
   * Bump `path-parse` from 1.0.6 to 1.0.7
   * Bump `glob-parent` from 5.1.0 to 5.1.2
   * Bump `lodash` from 4.17.19 to 4.17.21 in /test/js-babel
   * Bump `y18n` from 4.0.0 to 4.0.1
 * Drop `thread_safe` and `concurrent-ruby` dependencies
 * Add favicon to HTML if its attribute is present in AsciiDoc

### Documentation

 * Add link to https://asciidoctor-revealjs-examples.netlify.app/ in the documentation
 * Mention in the documentation that `revealjsdir` can be a CDN
 * Add maintenance branch procedure
 * Add downstream projects update procedure

## 4.1.0 (2020-12-19)

### Upgrade considerations

  * When a `background-video` attribute points to a file, that file is now looked up relative to the `imagesdir` document attribute.
    This new behavior aligns with what images and video macros already did.
    Existing slide decks using both `imagesdir` and `background-video` will need to move some files around.
    See [#356](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/356) for details.

### Enhancements

  * Introduced a `step` attribute to control the display order of elements
  * `%step` option can now be used on most blocks
  * Added `revealjs_disablelayout` attribute to disable layout ([#381](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/381))
  * Added support for Font Awesome icon sets using the `set`.
    For instance: `icon:font-awesome-flag[set=fab]` ([#393](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/393))
  * Upgraded Font Awesome to 5.15.1
  * Introduced an attribute to configure Font Awesome version `font-awesome-version` ([#392](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/392))
  * Added support for data attributes using AsciiDoc attributes prefixed by `data-` ([#241](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/241))
  * Added text alignment options to our _columns layout_ feature: `has-text-left`, `has-text-right` and `has-text-justified`.
    See [#354](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/354) for details.
  * Added a `mathjaxdir` attribute to control where MathJax is loaded from ([#350](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/350))
  * MathJax updated to version 2.7.6 (
    [#355](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/355),
    [#361](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/361))
  * Added new examples: MathJax, MathJax-CDN (
    [#350](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/350),
    [#359](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/359))
  * Documentation improvements (
    [#349](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/349),
    [#351](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/351),
    [#371](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/371),
    [#374](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/374))

### Compliance

  * Added support for footnotes ([#30](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/30))
  * Added support for built-in text alignments: `text-left`, `text-right`, `text-center` and `text-justify` ([#380](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/380))
  * `autoslide` attribute is now supported at the slide level (
    [#367](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/367),
    [#368](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/368))
  * Implemented the `muted` option for the video macro for YouTube and Vimeo ([#358](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/358))
  * `background-video` paths are now resolved using `media_uri` ([#356](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/356))

### Bug Fixes

  * Fixed a padding issue in _columns layout_ ([#372](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/372))
  * `autoplay` option fixed for YouTube and Vimeo videos ([#357](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/357))
  * Removed image resizing behavior when columns are wrapped in _columns layout_ feature (
    [#353](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/353),
    [#360](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/360))

### Infrastructure

  * Migrated CI jobs to GitHub Actions
  * Added Windows in CI build
  * Upgraded `asciidoctor-doctest` to v2.0.0.beta.7
  * Documentation migrated to Antora
  * Added an integration with [Netlify](https://www.netlify.com) to host specific slide deck examples (
    [#336](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/336),
    [#346](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/346))

### Release meta

* Released on: 2020-12-19
* Released by: [Guillaume Grossetie](https://github.com/ggrossetie)

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v4.1.0) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v4.0.1...v4.1.0) |
[milestone](https://github.com/asciidoctor/asciidoctor-reveal.js/milestone/11)

### Credits

Thanks to the following people who contributed to this release:

[Adrian Kosmaczewski](https://github.com/akosma),
[Dan Allen](https://github.com/mojavelinux),
[Guillaume Grossetie](https://github.com/ggrossetie),
[Olivier Bilodeau](https://github.com/obilodeau) and
[Romain Quinio](https://github.com/rquinio).


## 4.0.1 (2020-02-18)

Repackage for NPM.


## 4.0.0 (2020-02-18)

A major release with a ton of improvements!
All of reveal.js 3.8.0-3.9.2 new features are supported.
Added a new set of column layout options for quick slides design.
Highlight.js support improved.
Easier templates customizations.
New Java / JVM toolchain via [AsciidoctorJ-reveal.js](https://github.com/asciidoctor/asciidoctorj-reveal.js).
Support was added for Asciidoctor `docinfo` and `sectnums` attributes, `kbd` macro and callout styles were fixed.

See the *upgrade considerations* section for the list of potentially breaking changes.

### Upgrade considerations

  * Due to an upstream change in reveal.js 3.8.0, this back-end no longer supports earlier reveal.js versions.
    We added a compatibility matrix with reveal.js at the end of the README.
    See [#301](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/301) for details.
  * Using the attribute `background-opacity` to alter the opacity of the title slide no longer works.
    When the opacity feature was introduced we forgot to align with the other title slide attributes.
    The feature was introduced in 3.0.0 and the bug stayed in 3.1.0.
    Starting with 4.0.0 use `title-slide-background-opacity` instead.
    See issue [#323](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/323) for details.
  * The new _Columns layout_ feature required a new `<div>` that wraps all slide content (everything except the slide title).
    This might impact custom CSS with strict child relationships.
    See issue [#326](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/326) and PR [#332](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/332) for details.
  * We bundle Highlight.js instead of relying on reveal.js.
    We reduced the core set of supported languages and added the `highlightjs-languages` attribute to add specific languages on demand.
    Depending on what type of code you were highlighting, you might need to add your language using that attribute.
    See [#320](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/320) for details.
  * Our support of AsciiDoc `docinfo` attribute changed.
    We were previously injecting `docinfo-header.html` somewhere in the HTML `<head>`.
    Now, `docinfo-revealjs.html` goes last into the HTML `<head>`, `docinfo-header-revealjs.html` goes right before the first slide `<section>` and `docinfo-footer-revealjs.html` goes right after the last slide `<section>`.
    The new documentation is available [here](https://github.com/asciidoctor/asciidoctor-reveal.js#supplemental-content-with-docinfo)
    and the related tickets are [#198](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/198)
    and [#324](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/324).
  * Default highlight.js theme is monokai. This follows a reveal.js change.

### Enhancements

  * New _Columns layout_ feature which provides easy to use roles to create multiple columns in slides.
    See the https://github.com/asciidoctor/asciidoctor-reveal.js#columns-layout[feature's documentation] for usage details.
    See issue [#326](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/326) and PRs [#332](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/332), [#340](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/340) for details.
  * Built-in slim templates can now be overridden with `--template-dir` or `-T` when using the Ruby command-line interface ([#177](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/177), [#318](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/318), [#349](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/349))
  * Highlight.js is now bundled by us instead of reveal.js.
    You can add other languages not supported in the core set by using the `highlightjs-languages` attribute.
    It can also be loaded locally or from a CDN of your choice.
    See issues [#21](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/21), [#319](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/319) and [#320](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/320) for details.
  * We now support the Java / JVM ecosystem.
    This packaging happens in a separate project: https://github.com/asciidoctor/asciidoctorj-reveal.js[AsciidoctorJ reveal.js].
    See issue [#217](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/271) and PR [#337](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/337) for details.
  * Many new examples demonstrating various features
  * Documentation improvements ([#322](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/322))
  * Refactoring ([#327](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/327), [#330](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/330), [#333](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/333))

### Compliance

  * New reveal.js 3.8.0 and 3.9.0 features supported ([#301](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/301))
  ** Line numbers on source code blocks using Asciidoctor's `linenums` attribute
  ** Specific lines and step-by-step code highlights using Asciidoctor's `highlight` attribute
  ** reveal.js `data-preview` on links and images with link can be activated by using the `preview` and `link_preview` Asciidoctor attributes respectively
  ** New configuration options: `hash`, `navigationMode`, `shuffle`, `preloadIframes`, `totalTime`, `minimumTimePerSlide`, `hideInactiveCursor`, `hideCursorTime`, `previewLinks` (`data-preview-link`) and `mobileViewDistance` ([#301](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/301))
  * Added support for the `sectnums` AsciiDoc attribute ([#185](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/185), [#317](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/317))
  * Aligned our `docinfo` support to Asciidoctor Bespoke ([#198](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/198), [#324](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/324))
  * Support the `highlightjs-languages` attribute from Asciidocotor ([#319](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/319), [#320](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/320))
  * `background-opacity` title slide attribute renamed to `title-slide-background-opacity` ([#323](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/323), [#325](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/325))
  * Added support for the `kdb` macro to represent keyboard shortcuts ([#276](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/276), [#329](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/329))
  * Cosmetic improvements to callout lists ([#335](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/335))

### Bug Fixes

  * Line height CSS fix with code listing with line numbers ([#331](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/331), [#334](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/334))
  * Interactive debugging works again ([#322](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/322))
  * Fixed _Uncaught ReferenceError: require is not defined_ by dropping outdated documentation ([#344](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/344))

### Release meta

* Released on: 2020-02-18
* Released by: Olivier Bilodeau
* Release drink: [Lime Flavored Sparkling Water](https://defi.leclub28.com/en/p/47E2C422178348F)

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v4.0.0) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v3.1.0...v4.0.0) |
[milestone](https://github.com/asciidoctor/asciidoctor-reveal.js/milestone/8)

### Credits

Thanks to the following people who contributed to this release:

Guillaume Grossetie, Thomas and Olivier Bilodeau


## 3.1.0 (2020-01-18)

Fixed a regression with Font-Awesome brand icons, added a JavaScript CLI and standalone executables for Windows, Linux and macOS.

### Enhancements

  * We now provide native standalone executables for Windows, Linux and macOS using a Node to binary packager ([#259](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/259), [#308](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/308))
  * JavaScript stack now provides a CLI usable with `npx asciidoctor-revealjs` ([#308](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/308))
  * Updated to Font-Awesome 5.12.0 ([#305](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/305))
  * Ruby command line interface now shows Asciidoctor reveal.js version in addition to Asciidoctor version ([#313](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/313))
  * Updated dependencies: rake
  * Better tests ([#310](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/310), [#311](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/311))

### Bug Fixes

  * Added compatibility shim to Font Awesome 5 to fix brand icons rendering and more ([#304](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/304), [#305](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/305))

### Release meta

* Released on: 2020-01-18
* Released by: Olivier Bilodeau
* Release beer: Lupulus, Microbrasserie Charlevoix

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v3.1.0) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v3.0.0...v3.1.0) |
[milestone](https://github.com/asciidoctor/asciidoctor-reveal.js/milestone/9)

### Credits

Thanks to the following people who contributed to this release:

Guillaume Grossetie and Olivier Bilodeau


## 3.0.0 (2020-01-07)

An API breaking release for Asciidoctor.js users that brings a bright future of long term stability.
New Reveal.js features supported: background opacity, background positions, and PDF export.
AsciiDoc table options now supported.
A big FontAwesome update.
Many other little improvements and polish.

Special heads-up: we are already planning for another major release since Reveal.js 3.8 support will be considered a breaking change.
They changed how it is loaded and requires a template change incompatible with Reveal.js 3.1-3.7.

### Upgrade considerations

  * Node.js packaging changes!
    With the arrival of Asciidoctor.js 2.0.0 you can now use a command line interface (CLI) just like with Asciidoctor Ruby:

        $(npm bin)/asciidoctor -r @asciidoctor/reveal.js -b revealjs presentation.adoc

    If you want to keep generating your reveal.js presentations using the Node.js API,
    you need to change the following code.
    Instead of:

      ```js
       var asciidoctorRevealjs = require('asciidoctor-reveal.js');
       asciidoctorRevealjs.register()
       ```

    Use:

       ```js
       var asciidoctor = require('@asciidoctor/core')()
       var asciidoctorRevealjs = require('@asciidoctor/reveal.js')
       asciidoctorRevealjs.register()
       ```

  * Node.js package name changed from `asciidoctor-reveal.js` to `@asciidoctor/reveal.js` (
    [#252](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/252),
    [#291](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/291))
  * Custom CSS might require adjustments.
    Source and listing block encapsulation changed due to our migration to Asciidoctor 2.0.0 Syntax Highlighter API.
    See [#287](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/287).
  * Upgraded to Font-Awesome 5.8.2 from 4.3.0 which contains some backward incompatible changes ([#268](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/268))
  * Asciidoctor reveal.js now requires Asciidoctor 2.0.0+ or Asciidoctor.js 2.0.0+ ([#290](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/290))
  * Dropped support for end-of-life Ruby version 2.1 and 2.2 ([#247](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/247))

### Compliance

  * Added support for table frame, grid, header and alignment options ([#29](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/29), [#42](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/42), [#56](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/56), [#288](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/288))
  * Source code callout style aligned with Asciidoctor's ([#293](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/293), [#300](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/300))
  * Added support for Reveal.js data-background-opacity ([#269](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/269))
  * Added support for Reveal.js data-background-position ([#273](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/273), [#274](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/274))
  * Updated the process to include the generated converter in releases ([#265](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/265), [#302](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/302))

### Enhancements
  * Support for Asciidoctor.js 2.0.0+ which brings a command line interface ([#254](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/254))
  * Process updates, narrower install version range and compatibility matrix regarding Asciidoctor.js ([#187](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/187), [#303](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/303))
  * Migrated to Asciidoctor 2.0.0 new [Syntax Highlighter API](https://github.com/asciidoctor/asciidoctor/releases/tag/v2.0.0) ([#261](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/261), [#287](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/287))
  * Added support for Reveal.js PDF export options ([#277](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/277))
  * Upgraded to Font-Awesome 5.8.2 ([#268](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/268))
  * We now accept `reveal.js` as converter/backend name in addition to `revealjs` ([#253](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/253), [#297](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/297))
  * Babel integration example API updated to use Asciidoctor reveal.js current API ([#285](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/285), [#298](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/298))
  * Node.js package clean-ups ([#279](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/279), [#281](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/281), [#282](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/282))
  * Upgrade Opal to use a compatible version with Asciidoctor.js 2.0.3 ([#289](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/289))
  * Documentation improvements ([#292](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/292), [#302](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/302))
  * Improvements to tests ([#294](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/294))

### Bug fixes
  * Babel integration example updated for security ([#285](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/285))

### Infrastructure
  * Updated Travis' JRuby to fix issues with bundler ([#295](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/295))

### Release meta

* Released on: 2020-01-07
* Released by: Olivier Bilodeau
* Release beer: Porter Baltique Édition Spéciale 2019, Les Trois Mousquetaires

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v3.0.0) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v2.0.1...v3.0.0) |
[milestone](https://github.com/asciidoctor/asciidoctor-reveal.js/milestone/7)

### Credits

Thanks to the following people who contributed to this release:

Benjamin Schmid, Daniel Mulholland, Eiji Onchi, Gérald Quintana, Guillaume Grossetie and Olivier Bilodeau


## 2.0.1 (2019-12-04)

### Important Bug Fix

  * Fixed an issue that caused all `reveal.js` options in CamelCase to use the default value instead of one specified as an AsciiDoc attribute ([#263](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/263), [#267](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/267))

### Compliance

  * Dropped support for verse table cells ([#246](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/246)).
    Asciidoctor 2.0 dropped it, we followed.

### Enhancements

  * Documentation improvements (
    [#264](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/264),
    [#278](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/278),
    [#280](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/280))

### Bug Fixes

  * yarn.lock updates for security ([#283](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/283))

### Release meta

* Released on: 2019-12-04
* Released by: Olivier Bilodeau
* Release whisky: Lot No. 40 Single Copper Pot Still Rye Whisky

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v2.0.1) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v2.0.0...v2.0.1)

### Credits

Thanks to the following people who contributed to this release:

Benjamin Schmid, Guillaume Grossetie, Olivier Bilodeau


## 2.0.0 (2019-02-28)

### Upgrade considerations

  * Node.js API change!
    If you generate your reveal.js presentations using the node/javascript toolchain, you need to change how the Asciidoctor reveal.js back-end is registered to Asciidoctor.js.
    Instead of `require('asciidoctor-reveal.js')` you need to do:

       ```js
       var asciidoctorRevealjs = require('asciidoctor-reveal.js');
       asciidoctorRevealjs.register()
       ```
    This change enables new use cases like embedding a presentation in a React web app.

  * Anchor links generated by Asciidoctor reveal.js will change from now on when revealjs_history is set to true (default is false).
    This is the consequence of upstream fixing a long standing issue (see [#1230](https://github.com/hakimel/reveal.js/pull/1230) and [#2037](https://github.com/hakimel/reveal.js/pull/2037)) and us removing a workaround (see [#232](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/232)).
    Explicit anchors are not affected.
  * Custom CSS might require adjustments.
    Source and listing block are less deeply nested into `div` blocks now.
    See [#195](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/195) and [#223](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/223).
  * The reveal.js `marked` and `markdown` plugins are disabled by default now.
    It is unlikely that they could have been used anyway.
    See [#204](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/204).
  * Dropped the ability to override the Reveal.JS theme and transitions dynamically with the URL query.
    Was not compatible with Reveal.JS 3.x series released 4 years ago.

### Enhancements

  * Easier speaker notes: a `.notes` role that apply to many AsciiDoc blocks (open, sidebar and admonition) ([#202](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/202))
  * Added a role `right` that would apply a `float: right` to any block where it would be assigned ([#197](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/197), [#213](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/213), [#215](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/215))
  * Allow the background color of slides to be set using CSS ([#16](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/16), [#220](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/220), [#226](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/226), [#229](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/229))
  * Reveal.js's fragmentInURL option now supported ([#206](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/206), [#214](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/214))
  * Documentation improvements ([#141](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/141), [#182](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/182), [#190](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/190), [#203](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/203), [#215](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/215), [#216](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/216), [#222](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/222))
  * Support for Asciidoctor.js 1.5.6 and build simplification ([#189](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/189), [#217](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/217))
  * Support to specify and use reveal.js plugins without modifying Asciidoctor reveal.js's source code ([#196](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/196), [#118](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/118), [#201](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/201), [#204](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/204))
  * Node / Javascript back-end is now loaded on-demand with the `register()` method.
    This allows embedding Asciidoctor reveal.js into React or any other modern Javascript environment.
    ([#205](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/205), [#218](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/218), [#219](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/219))
  * `revealjsdir` attribute is set to a more sensible default when running under Node.js ([#191](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/191), [#228](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/228))
  * Node / Javascript back-end updated to use Asciidoctor.js 1.5.9.
    This extension is built with Opal 0.11.99.dev (6703d8d) in order to be compatible.
    ([#227](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/227), [#240](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/240))

### Compliance

  * AsciiDoc source callout icons now work ([#54](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/54), [#168](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/168), [#224](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/224))
  * New reveal.js 3.7.0 features supported: `controlsTutorial`, `controlsLayout`, `controlsBackArrows`, new `slideNumber` formats, `showSlideNumber`, `autoSlideMethod`, `parallaxBackgroundHorizontal`, `parallaxBackgroundVertical` and `display` configuration parameters are now supported ([#212](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/212), [#239](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/239), [#208](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/208), [#242](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/242))
  * Asciidoctor 2.0 ready ([#245](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/245))

### Bug Fixes

  * Reveal.js' `stretch` class now works with listing blocks ([#195](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/195), [#223](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/223))
  * Auto-generated slide IDs with unallowed characters (for revealjs history) now work properly.
    Upstream reveal.js fixed a bug in 3.7.0 ([#2037](https://github.com/hakimel/reveal.js/pull/2037)) and we removed our broken workaround.
    ([#192](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/192), [#232](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/232))

### Infrastructure

  * Travis testing prepared for upcoming Asciidoctor 2.0 ([#216](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/216))
  * Travis testing for Ruby 2.6 ([#243](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/243))

### Release meta

* Released on: 2019-02-28
* Released by: Olivier Bilodeau
* Release beer: President's Choice Blonde Brew De-alcoholized Beer (Sober February Successfully Completed!)

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v2.0.0) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v1.1.3...v2.0.0) |
[milestone](https://github.com/asciidoctor/asciidoctor-reveal.js/milestone/6)

### Credits

Thanks to the following people who contributed to this release:

a4z, Dan Allen, Guillaume Grossetie, Harald, Jakub Jirutka, Olivier Bilodeau, stevewillson, Vivien Didelot


## 1.1.3 (2018-01-31)

A repackage of 1.1.2 with a fix for Ruby 2.5 environments

### Bug fixes

  * Worked around a problem in ruby-beautify with the compiled Slim template under Ruby 2.5

### Release meta

* Released on: 2018-01-31
* Released by: Olivier Bilodeau
* Release coffee: Santropol Dark Espresso

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v1.1.3) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v1.1.2...v1.1.3)

### Credits

Thanks to the following people who contributed to this release:

Jakub Jirutka, Olivier Bilodeau


## 1.1.2 (2018-01-30)

**NOTE:** No packaged version of this release were produced.

A bugfix release due to a problem rendering tables using the Javascript / Node.js toolchain.

###  Enhancements

  * Documentation improvements ([#181](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/181))

### Bug fixes

  * Fixed crash with presentations with a table used from Javascript/Node.js setup ([#178](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/178))

### Release meta

* Released on: 2018-01-30
* Released by: Olivier Bilodeau
* Release beer: A sad Belgian Moon in a Smoke Meat joint

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v1.1.2) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v1.1.1...v1.1.2)

### Credits

Thanks to the following people who contributed to this release:

Guillaume Grossetie, Tobias Placht, Olivier Bilodeau


## 1.1.1 (2018-01-03)

An emergency bugfix release due to a problem in the Ruby Gem package

### Enhancements

  * Documentation improvements ([#163](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/163), [#165](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/165), [#169](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/169), [#173](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/173), [#175](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/175))

### Compliance

  * Code listing callouts now work properly ([#22](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/22), [#166](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/166), [#167](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/167))
  * More source code listing examples and tests ([#163](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/163), [#170](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/170))

### Bug fixes

  * The version 1.1.0 Ruby Gem was broken due to a packaging error ([#172](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/172))

### Release meta

* Released on: 2018-01-03
* Released by: Olivier Bilodeau
* Release beer: Croque-Mort Double IPA, À la fût

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v1.1.1) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v1.1.0...v1.1.1) |
[milestone](https://github.com/asciidoctor/asciidoctor-reveal.js/milestone/5)

### Credits

Thanks to the following people who contributed to this release:

Dietrich Schulten, Olivier Bilodeau


## 1.1.0 (2017-12-25) - @obilodeau

### Enhancements

  * Support for Reveal.JS 3.5.0+ ([#146](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/146), [#151](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/151))
  * Support for Asciidoctor 1.5.6 ([#132](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/132), [#136](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/136), [#142](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/142))
  * Support for Asciidoctor.js 1.5.6-preview.4 ([#130](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/130), [#143](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/143), [#156](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/156))
  * Compiling slim templates to Ruby allows us to drop Jade templates for Asciidoctor.js users
    ([#63](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/63), [#131](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/131))
  * Documentation polish ([#153](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/153), [#158](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/158) and more)

### Compliance

  * Users of Asciidoctor (Ruby) and Asciidoctor.js (Javascript) now run the same set of templates meaning that we achieved feature parity between the two implementations
    ([#63](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/63), [#131](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/131))

### Bug fixes

  * Reveal.js https://github.com/hakimel/reveal.js/#configuration[history feature] now works.
    We are working around Reveal.js' section id character limits.
    ([#127](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/127), [#150](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/150), https://github.com/hakimel/reveal.js/issues/1346[hakimel/reveal.js#1346])

### Infrastructure

  * https://github.com/asciidoctor/asciidoctor-doctest[Asciidoctor-doctest] integration.
    This layer of automated testing should help prevent regressions and improve our development process.
    ([#92](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/92), [#116](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/116))
  * Travis-CI integration to automatically run doctests and examples AsciiDoc conversions
  * Travis-CI tests are triggered by changes done in Asciidoctor.
    We will detect upstream changes affecting us sooner.
  * Smoke tests for our Javascript / Node / Asciidoctor.js toolchain (integrated in Travis-CI also)
  * `npm run examples` will convert all examples using the Javascript / Node / Asciidoctor.js toolchain ([#149](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/149))
  * `rake examples:serve` will run a Web server from `examples/` so you can preview rendered examples ([#154](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/154))

### Release meta

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v1.1.0) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v1.0.4...v1.1.0)

### Credits

Thanks to the following people who contributed to this release:

@jirutka, Dan Allen, Guillaume Grossetie, Jacob Aae Mikkelsen, Olivier Bilodeau, Rahul Somasunderam


## 1.0.4 (2017-09-27) - @obilodeau

### Bug fixes

  * Dependency problems leading to crashes when used from Asciidoctor.js ([#145](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/145))

### Release meta

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v1.0.4) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v1.0.3...v1.0.4)

### Credits

Thanks to the following people who contributed to this release:

Olivier Bilodeau, Guillaume Grossetie


## 1.0.3 (2017-08-28) - @obilodeau

### Enhancements

  * Documentation improvements

### Compliance

  * Added `data-state: title` to the title slide ([#123](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/123))

### Bug fixes

  * Pinned Asciidoctor version requirement to 1.5.4 to avoid dealing with [#132](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/132) in the 1.0.x series
  * Fixed consistency issues with boolean values handling in revealjs settings ([#125](https://github.com/asciidoctor/asciidoctor-reveal.js/issues/125))

### Release meta

[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v1.0.3) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v1.0.2...v1.0.3)

### Credits

Thanks to the following people who contributed to this release:

Dan Allen, nipa, Olivier Bilodeau, Pi3r


## 1.0.2 (2016-12-22) - @obilodeau

### Enhancements

  * Ruby back-end is now compiled in Javascript with Opal (#115)
  * Documentation improvements

### Release meta

[issues resolved](https://github.com/asciidoctor/asciidoctor-reveal.js/issues?q=milestone%3A1.0.2) |
[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v1.0.2) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v1.0.1...v1.0.2)

### Credits

Thanks to the following people who contributed to this release:

Dan Allen, Guillaume Grossetie, Olivier Bilodeau


## 1.0.1 (2016-10-12) - @obilodeau

### Enhancements

  * Documentation: aligned release process for both npm and ruby gems packages
  * npm package in sync with ruby gem

### Release meta

Released by @obilodeau

[issues resolved](https://github.com/asciidoctor/asciidoctor-reveal.js/issues?q=milestone%3A1.0.1) |
[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v1.0.1) |
[full diff](https://github.com/asciidoctor/asciidoctor-reveal.js/compare/v1.0.0...v1.0.1)

### Credits

Thanks to the following people who contributed to this release:

Olivier Bilodeau


## 1.0.0 (2016-10-06) - @obilodeau

Since this is the first ever "release" of asciidoctor-reveal.js (we used to do continuous improvements w/o releases in the past), this list focuses on the major enhancements introduced over the last few weeks.

### Enhancements

  * Initial release
  * Ruby package (#93)
  * Node package (#95)
  * `:customcss:` attribute for easy per-presentation CSS (#85)
  * Video support improvements (#81)
  * Reveal.js `data-state` support (#61)
  * Subtitle partioning (#70)
  * Background image rework (#52)
  * `:imagesdir:` properly enforced (#17, #67)

### Release meta

Released by @obilodeau

[issues resolved](https://github.com/asciidoctor/asciidoctor-reveal.js/issues?q=milestone%3A1.0.0) |
[git tag](https://github.com/asciidoctor/asciidoctor-reveal.js/releases/tag/v1.0.0)

### Credits

Thanks to the following people who contributed to this release:

Alexander Heusingfeld, Andrea Bedini, Antoine Sabot-Durand, Brian Street, Charles Moulliard, Dan Allen, Danny Hyun, Emmanuel Bernard, gtoast, Guillaume Grossetie, Jacob Aae Mikkelsen, Jakub Jirutka, Jozef Skrabo, Julien Grenier, Julien Kirch, kubamarchwicki, lifei, Nico Rikken, nipa, Olivier Bilodeau, Patrick van Dissel, phrix32, Rahman Usta, Robert Panzer, Rob Winch, Thomas and Wendell Smith
