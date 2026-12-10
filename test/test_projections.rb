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

  def test_rebuild_resets_and_replays_existing_events
    event_store = RubyEventStore::Client.new(repository: RubyEventStore::InMemoryRepository.new)
    app = Usuba::App.new(slices: SLICES, event_store:)
    events = [Tally::Counted.new, Tally::Counted.new]
    event_store.publish(events)

    app.rebuild_projections

    assert_equal events.map(&:event_id), Tally::Projection.seen
  end
end
