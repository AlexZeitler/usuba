# frozen_string_literal: true

require "dry/struct"
require_relative "types"

module Usuba
  # Base class for commands whose input is described by a dry-struct schema.
  class Command < Dry::Struct
    transform_keys(&:to_sym)
  end
end
