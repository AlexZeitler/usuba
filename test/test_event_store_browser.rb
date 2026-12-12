# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestEventStoreBrowser < Minitest::Test
  def test_serves_browser_for_the_apps_event_store
    event_store = RubyEventStore::Client.new(repository: RubyEventStore::InMemoryRepository.new)
    app = Usuba::App.new(event_store:)

    browser = Rack::MockRequest.new(app.event_store_browser)
    response = browser.get("/")
    response = browser.get(response.location) if response.redirect?

    assert_equal 200, response.status
  end
end
