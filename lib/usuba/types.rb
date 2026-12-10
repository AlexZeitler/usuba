# frozen_string_literal: true

require "dry/types"

module Usuba
  # Dry::Types for event and command schemas, e.g. Usuba::Types::String.
  module Types
    include Dry.Types()
  end
end
