# frozen_string_literal: true

require "yard"

module YARD
  module Markdown
  end
end

# Feature 1: Register @transcribe tag
YARD::Tags::Library.define_tag('Transcribe', :transcribe) unless YARD::Tags::Library.instance_methods.include?(:transcribe_tag)

# Custom template options accessible from templates
class YARD::Templates::TemplateOptions
  attr_accessor :only_tagged unless method_defined?(:only_tagged)
  attr_accessor :single_file unless method_defined?(:single_file)
  attr_accessor :output_file unless method_defined?(:output_file)
end

# Pre-process custom CLI flags from ARGV before YARD's optparse sees them
module YARD::Markdown
  OPTIONS = {} unless defined?(OPTIONS)
  if defined?(::ARGV) && OPTIONS.empty?
    OPTIONS[:only_tagged] = !!::ARGV.delete('--only-tagged')
    OPTIONS[:single_file] = !!(::ARGV.delete('--single-file') || ::ARGV.delete('-S'))
    if (idx = ::ARGV.index('--output-file'))
      OPTIONS[:output_file] = ::ARGV[idx + 1]
      ::ARGV.delete_at(idx + 1)
      ::ARGV.delete_at(idx)
    end
  end
end

YARD::Templates::Engine.register_template_path File.dirname(__FILE__) + "/../templates"
