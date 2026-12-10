# frozen_string_literal: true

require "test_helper"

class TestProjections < Minitest::Test
  SLICES = File.expand_path("fixtures/projections", __dir__)

  def test_subscribes_projection_to_its_events
    event_store = RubyEventStore::Client.new(repository: RubyEventStore::InMemoryRepository.new)
    Usuba::App.new(slices: SLICES, event_store:)

    event = Tally::Counted.new
    event_store.publish(event)

    assert_includes Tally::Projection.seen, event.event_id
  end
end
