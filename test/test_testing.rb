# frozen_string_literal: true

require "test_helper"
require "usuba/testing"

module TestingFixtures
  class QuoteCreated < Usuba::Event
    attribute :quote_id, Usuba::Types::String
  end

  class CreateQuote < Usuba::Command
    attribute :quote_id, Usuba::Types::String
  end

  class Handler
    def call(command, event_store:)
      event_store.publish(
        QuoteCreated.new(data: command.to_h),
        stream_name: "Quote$#{command.quote_id}",
        expected_version: :none
      )
    end
  end
end

class TestTesting < Minitest::Test
  include Usuba::Testing
  include TestingFixtures

  def test_then_passes_when_expected_events_are_published
    spec(Handler.new)
      .when(CreateQuote.new(quote_id: "q-1"))
      .then(QuoteCreated.new(data: { quote_id: "q-1" }))
  end

  def test_then_fails_when_other_events_are_published
    assert_raises(Minitest::Assertion) do
      spec(Handler.new)
        .when(CreateQuote.new(quote_id: "q-1"))
        .then(QuoteCreated.new(data: { quote_id: "q-2" }))
    end
  end

  def test_given_events_are_not_reported_as_published
    spec(Handler.new)
      .given("Quote$q-0", QuoteCreated.new(data: { quote_id: "q-0" }))
      .when(CreateQuote.new(quote_id: "q-1"))
      .then(QuoteCreated.new(data: { quote_id: "q-1" }))
  end

  def test_then_raises_passes_when_handler_raises
    spec(Handler.new)
      .given("Quote$q-1", QuoteCreated.new(data: { quote_id: "q-1" }))
      .when(CreateQuote.new(quote_id: "q-1"))
      .then_raises(RubyEventStore::WrongExpectedEventVersion)
  end
end
