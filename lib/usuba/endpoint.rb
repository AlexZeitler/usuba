# frozen_string_literal: true

require_relative "rendering"

module Usuba
  # Declares which methods of an endpoint answer which HTTP method, e.g. `post def submit_form(env)`.
  module Endpoint
    VERBS = %i[get post put patch delete].freeze

    def self.included(base)
      base.include(Rendering)
      base.extend(ClassMethods)
    end

    # Class-level declarations such as `get def create_quote(env)`.
    module ClassMethods
      VERBS.each do |verb|
        define_method(verb) { |name| actions[name] = verb.to_s.upcase }
      end

      def actions
        @actions ||= {}
      end
    end
  end
end
