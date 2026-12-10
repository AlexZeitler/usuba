# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestApplication < Minitest::Test
  ROOT = File.expand_path("fixtures/application", __dir__)

  def test_serves_slices_and_translations_from_root
    app = Usuba.application(root: ROOT, event_store: in_memory_event_store)
    response = Rack::MockRequest.new(app).get("/ops/health-check")

    assert_equal 200, response.status
    assert_equal "All systems go", response.body
  end

  private

  def in_memory_event_store
    RubyEventStore::Client.new(repository: RubyEventStore::InMemoryRepository.new)
  end
end
