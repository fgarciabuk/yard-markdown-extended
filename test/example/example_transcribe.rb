# frozen_string_literal: true

# @transcribe
# A tagged class
class TaggedClass
  # @transcribe
  # A tagged method
  def tagged_method; end

  # Not tagged
  def untagged_method; end
end

# Not tagged at all
class UntaggedClass
  def some_method; end
end
