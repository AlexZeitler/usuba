# frozen_string_literal: true

require "active_support/core_ext/hash/keys"
require "dry/struct"
require "ruby_event_store"
require "securerandom"
require_relative "types"

module Usuba
  # Base class for events whose data is described by a dry-struct schema.
  class Event < RubyEventStore::Event
    # Base for the schema struct each event class gets.
    class Schema < Dry::Struct
      transform_keys(&:to_sym)
    end

    class << self
      def schema
        @schema ||= Class.new(superclass.respond_to?(:schema) ? superclass.schema : Schema)
      end

      def attribute(name, type)
        schema.attribute(name, type)
        define_method(name) { data[name] }
      end
    end

    def initialize(event_id: SecureRandom.uuid, metadata: nil, data: {})
      super(event_id:, metadata:, data: validate(data.deep_symbolize_keys))
    end

    private

    def validate(data)
      schema = self.class.schema
      schema.attribute_names.empty? ? data : schema.new(data).to_h
    end
  end
end
