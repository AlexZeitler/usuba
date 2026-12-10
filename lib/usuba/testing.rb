# frozen_string_literal: true

require "ruby_event_store"

module Usuba
  # Given/When/Then specifications for slice handlers.
  module Testing
    def spec(handler, **dependencies)
      Spec.new(self, handler, dependencies)
    end

    # One specification: history, command and expected outcome.
    class Spec
      def initialize(test, handler, dependencies)
        @test = test
        @handler = handler
        @dependencies = dependencies
        @event_store = RubyEventStore::Client.new(repository: RubyEventStore::InMemoryRepository.new)
      end

      def given(stream_name, *events)
        @event_store.publish(events, stream_name:, expected_version: :auto)
        self
      end

      def when(command)
        @command = command
        self
      end

      def then(*expected)
        @test.assert_equal(fingerprint(expected), fingerprint(run))
      end

      def then_raises(error_class)
        @test.assert_raises(error_class) { run }
      end

      private

      def run
        before = @event_store.read.to_a.size
        @handler.call(@command, event_store: @event_store, **@dependencies)
        @event_store.read.to_a.drop(before)
      end

      def fingerprint(events)
        events.map { |event| [event.class, event.data] }
      end
    end
  end
end
