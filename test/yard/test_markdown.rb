# frozen_string_literal: true

require 'test_helper'
require 'csv'
require 'tmpdir'

require_relative '../support/markdown_validator'

class YARD::TestMarkdown < Minitest::Test
  ROOT = File.expand_path('../..', __dir__)

  def test_generates_markdown_for_yard_source
    with_generated_docs('example_yard.rb') do |output_dir|
      assert_equal true, MarkdownValidator.new(output_dir).validate!.positive?

      salmon = File.read(File.join(output_dir, 'Salmon.md'))

      assert_includes salmon, '# Class Salmon'
      assert_includes salmon, '<a id="method-i-sustainable-3F"></a>'
      assert_includes salmon, '## Public Instance Methods'
      refute_includes salmon, '#Instance Methods'
      refute_includes salmon, '[](#'

      index_rows = CSV.read(File.join(output_dir, 'index.csv'), headers: true)
      refute(index_rows.any? { |row| row['name'] == 'Fish.DEFAULT_SALMON_SPEED' })
      assert(index_rows.any? { |row| row['name'] == 'Salmon.MAX_SPEED' })
    end
  end

  def test_generates_markdown_for_rdoc_style_source
    with_generated_docs('example_rdoc.rb') do |output_dir|
      assert_equal true, MarkdownValidator.new(output_dir).validate!.positive?

      bird = File.read(File.join(output_dir, 'Bird.md'))
      refute_includes bird, '_fly_impl(_direction, _velocity)'
      assert_includes bird, '### `fly(direction, velocity)`'
    end
  end

  def test_index_links_point_to_existing_anchors
    with_generated_docs('example_yard.rb') do |output_dir|
      CSV.foreach(File.join(output_dir, 'index.csv'), headers: true) do |row|
        path = row['path']
        file_name, anchor = path.split('#', 2)
        full_path = File.join(output_dir, file_name)

        assert File.file?(full_path), "missing file for #{path}"
        next unless anchor

        content = File.read(full_path)
        assert_includes content, "<a id=\"#{anchor}\"></a>", "missing anchor #{anchor} in #{file_name}"
      end
    end
  end

  def test_source_file_path_in_output
    with_generated_docs('example_yard.rb') do |output_dir|
      salmon = File.read(File.join(output_dir, 'Salmon.md'))
      assert_includes salmon, '**Archivo:**'
      assert_includes salmon, 'example_yard.rb'
    end
  end

  def test_only_tagged_filters_objects
    with_generated_docs('test/example/example_transcribe.rb', markdown_options: { only_tagged: true }) do |output_dir|
      index_rows = CSV.read(File.join(output_dir, 'index.csv'), headers: true)
      names = index_rows.map { |row| row['name'] }
      assert(names.any? { |n| n&.start_with?('TaggedClass') }, "TaggedClass should be in index")
      refute(names.any? { |n| n&.start_with?('UntaggedClass') }, "UntaggedClass should not be in index")
    end
  end

  def test_without_only_tagged_includes_all
    with_generated_docs('test/example/example_transcribe.rb') do |output_dir|
      index_rows = CSV.read(File.join(output_dir, 'index.csv'), headers: true)
      names = index_rows.map { |row| row['name'] }
      assert(names.any? { |n| n&.start_with?('TaggedClass') }, "TaggedClass should be in index")
      assert(names.any? { |n| n&.start_with?('UntaggedClass') }, "UntaggedClass should be in index")
    end
  end

  def test_single_file_generates_one_file
    with_generated_docs('test/example/example_transcribe.rb', markdown_options: { single_file: true }) do |output_dir|
      md_files = Dir.glob(File.join(output_dir, '*.md'))
      assert_equal 1, md_files.size, "Expected exactly 1 .md file, got: #{md_files.map { |f| File.basename(f) }.inspect}"
      assert File.exist?(File.join(output_dir, 'index.csv')), 'index.csv should exist'
    end
  end

  def test_single_file_contains_all_classes
    with_generated_docs('test/example/example_transcribe.rb', markdown_options: { single_file: true }) do |output_dir|
      content = File.read(File.join(output_dir, 'documentation.md'))
      assert_includes content, 'TaggedClass'
      assert_includes content, 'UntaggedClass'
    end
  end

  def test_output_file_custom_name
    with_generated_docs(
      'test/example/example_transcribe.rb',
      markdown_options: { single_file: true, output_file: 'custom.md' }
    ) do |output_dir|
      assert File.exist?(File.join(output_dir, 'custom.md')), 'custom.md should exist'
      refute File.exist?(File.join(output_dir, 'documentation.md')), 'documentation.md should not exist'
    end
  end

  private

  def with_generated_docs(source_file, markdown_options: {})
    Dir.mktmpdir('yard-markdown-test') do |output_dir|
      YARD::Registry.clear
      YARD::Markdown::OPTIONS.replace(markdown_options)

      result = YARD::CLI::Yardoc.run(
        '--no-stats',
        '--quiet',
        '--format',
        'markdown',
        '--load',
        "#{ROOT}/lib/yard-markdown.rb",
        '--output-dir',
        output_dir,
        "#{ROOT}/#{source_file}"
      )

      assert_equal true, result
      yield output_dir
    ensure
      YARD::Markdown::OPTIONS.replace({})
    end
  end
end
