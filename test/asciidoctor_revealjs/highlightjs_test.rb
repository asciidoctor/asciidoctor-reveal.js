# frozen_string_literal: true

require_relative '../test_helper'

module Asciidoctor
  module Revealjs
    class HighlightjsTest < Minitest::Test
      def convert(source, attributes = {})
        ::Asciidoctor.convert source, safe: :safe, backend: 'revealjs', header_footer: true,
                                      attributes: { 'source-highlighter' => 'highlightjs' }.merge(attributes)
      end

      def test_code_block_gets_the_hljs_language_class
        html = convert <<~ADOC
          [source,ruby]
          ----
          puts 'hi'
          ----
        ADOC

        assert_includes html, 'class="language-ruby hljs"'
      end

      def test_code_block_without_a_language_falls_back_to_none
        html = convert <<~ADOC
          [source]
          ----
          plain text
          ----
        ADOC

        assert_includes html, 'class="language-none hljs"'
      end

      def test_linenums_attribute_enables_line_numbers_without_a_range
        html = convert <<~ADOC
          [source%linenums,ruby]
          ----
          puts 'hi'
          ----
        ADOC

        assert_includes html, 'data-line-numbers=""'
      end

      def test_highlight_attribute_expands_a_range_into_individual_line_numbers
        html = convert <<~ADOC
          [source,ruby,highlight="1..3"]
          ----
          a
          b
          c
          ----
        ADOC

        assert_includes html, 'data-line-numbers="1,2,3"'
      end

      def test_highlight_attribute_supports_reveal_js_steps_separated_by_pipe
        html = convert <<~ADOC
          [source,ruby,highlight="1..2|4"]
          ----
          a
          b
          c
          d
          ----
        ADOC

        assert_includes html, 'data-line-numbers="1,2|4"'
      end

      def test_highlight_steps_follow_the_step_index_of_the_block
        html = convert <<~ADOC
          [source,ruby,highlight="1|2|3",step=0]
          ----
          a
          b
          c
          ----
        ADOC

        # the block (and its first highlight step) is revealed at index 0,
        # the reveal.js plugin numbers the next highlight steps from the index on <code>
        assert_includes html, '<div class="listingblock fragment" data-fragment-index="0">'
        assert_includes html, 'data-line-numbers="1|2|3" data-fragment-index="1"'
      end

      def test_highlight_steps_follow_the_data_fragment_index_of_the_block
        html = convert <<~ADOC
          [source,ruby,highlight="1|2",role=fragment,data-fragment-index=3]
          ----
          a
          b
          ----
        ADOC

        assert_includes html, 'data-line-numbers="1|2" data-fragment-index="4"'
      end

      def test_single_highlight_step_does_not_get_a_fragment_index
        html = convert <<~ADOC
          [source,ruby,highlight="1..2",step=0]
          ----
          a
          b
          ----
        ADOC

        assert_includes html, 'data-line-numbers="1,2" data-lang="ruby"'
      end

      def test_highlight_steps_without_an_index_on_the_block_do_not_get_a_fragment_index
        html = convert <<~ADOC
          [source,ruby,highlight="1|2"]
          ----
          a
          b
          ----
        ADOC

        assert_includes html, 'data-line-numbers="1|2" data-lang="ruby"'
      end

      def test_start_attribute_sets_the_number_of_the_first_line
        html = convert <<~ADOC
          [source%linenums,ruby,start=10]
          ----
          a
          b
          ----
        ADOC

        assert_includes html, 'data-line-numbers="" data-ln-start-from="10"'
      end

      def test_highlight_attribute_refers_to_the_line_numbers_shifted_by_start
        html = convert <<~ADOC
          [source%linenums,ruby,start=10,highlight="10..11|12",step=0]
          ----
          a
          b
          c
          ----
        ADOC

        # the reveal.js plugin highlights lines by position, not by number
        assert_includes html, 'data-line-numbers="1,2|3" data-fragment-index="1" data-ln-start-from="10"'
      end

      def test_start_attribute_is_ignored_without_line_numbers
        html = convert <<~ADOC
          [source,ruby,start=10]
          ----
          a
          ----
        ADOC

        refute_includes html, 'data-ln-start-from="'
      end

      def test_start_attribute_set_to_the_default_does_not_add_an_offset
        html = convert <<~ADOC
          [source%linenums,ruby,start=1]
          ----
          a
          ----
        ADOC

        refute_includes html, 'data-ln-start-from="'
      end

      def test_trim_option_adds_data_trim
        html = convert <<~ADOC
          [source%trim,ruby]
          ----

          puts 'hi'

          ----
        ADOC

        assert_includes html, 'data-trim=""'
      end

      def test_docinfo_uses_the_default_monokai_theme_by_default
        html = convert 'no code blocks here'

        assert_includes html, 'dist/plugin/highlight/monokai.css'
      end

      def test_docinfo_honors_a_custom_theme_attribute
        html = convert 'no code blocks here', 'highlightjs-theme' => 'https://example.org/theme.css'

        assert_includes html, 'https://example.org/theme.css'
      end

      def test_docinfo_adds_a_script_tag_for_each_requested_language
        html = convert 'no code blocks here', 'highlightjs-languages' => 'ruby,yaml'

        assert_includes html, 'languages/ruby.min.js'
        assert_includes html, 'languages/yaml.min.js'
      end

      def test_docinfo_configures_hljs_before_registering_the_reveal_js_plugin
        html = convert 'no code blocks here'

        # The reveal.js `highlight` plugin highlights every code block as soon as
        # it registers itself (Reveal.initialize() is already running by the time
        # this docinfo footer script runs, so late plugin registration triggers
        # highlighting immediately). hljs.configure({ ignoreUnescapedHTML: true })
        # must therefore run before Reveal.registerPlugin('highlight', ...), not
        # after: configuring hljs only after the plugin already highlighted every
        # block (the previous order) corrupts the line-numbers/highlight-lines
        # markup on every subsequent highlight pass, showing up as duplicated
        # nested <span> wrappers and washed-out/ungraded syntax colors (#525).
        configure_index = html.index('hljs.configure(')
        register_plugin_index = html.index("Reveal.registerPlugin( 'highlight', Plugin )")

        refute_nil configure_index
        refute_nil register_plugin_index
        assert_operator configure_index, :<, register_plugin_index
      end

      def test_docinfo_does_not_call_hljs_highlight_all
        html = convert 'no code blocks here'

        # hljs.highlightAll() is redundant: the registered reveal.js `highlight`
        # plugin already highlights every "pre code" block itself
        # (highlightOnLoad defaults to true), so calling it a second time here
        # only adds confusion (see #525).
        refute_includes html, 'hljs.highlightAll()'
      end

      def test_html5_backend_gets_the_plain_built_in_highlightjs_behavior
        # Registering this adapter for 'highlightjs'/'highlight.js' overrides the
        # built-in highlight.js syntax highlighter for every backend, not just
        # revealjs - the SyntaxHighlighter registry has no notion of "per
        # backend". Requiring this gem must not change how any other backend
        # renders source blocks (see #489).
        source = <<~ADOC
          [source,ruby]
          ----
          puts 'hi'
          ----
        ADOC
        with_lib = ::Asciidoctor.convert source, safe: :safe, backend: 'html5', header_footer: true,
                                                 attributes: { 'source-highlighter' => 'highlightjs' }

        refute_includes with_lib, 'data-noescape'
        assert_includes with_lib, '<pre class="highlightjs highlight"><code class="language-ruby hljs" data-lang="ruby">'
      end
    end
  end
end
