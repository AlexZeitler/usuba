# frozen_string_literal: true

require "dry/struct"
require_relative "types"
require_relative "messages"

module Usuba
  # Base class for commands whose input is described by a dry-struct schema.
  class Command < Dry::Struct
    transform_keys(&:to_sym)

    # Outcome of validating raw input against a command's schema.
    Result = Data.define(:command, :errors, :values) do
      def success? = errors.empty?
      def failure? = !success?
    end

    def self.validate(params)
      values = params.to_h.transform_keys(&:to_sym).slice(*attribute_names)
      errors = schema.keys.each_with_object({}) do |key, found|
        message = error_for(key, values)
        found[key.name] = message if message
      end
      Result.new(command: errors.empty? ? new(values) : nil, errors:, values:)
    end

    def self.error_for(key, values)
      return Messages.translate(self, key.name, :missing) if key.required? && !values.key?(key.name)
      return unless values.key?(key.name)

      result = key.type.try(values[key.name])
      Messages.translate(self, key.name, result.error) if result.failure?
    end
    private_class_method :error_for
  end
end
