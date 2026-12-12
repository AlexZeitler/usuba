# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestSliceDiscovery < Minitest::Test
  FIXTURES = File.expand_path("fixtures", __dir__)

  def test_derives_path_from_slice_name
    response = client("slices").get("/greeting")

    assert_equal 200, response.status
    assert_equal "Hello from a slice", response.body
  end

  def test_derives_path_from_context_and_feature
    response = client("contexts").get("/sales/create-quote")

    assert_equal 200, response.status
    assert_equal "text/html; charset=utf-8", response.content_type
    assert_includes response.body, "<h1>New quote</h1>"
  end

  def test_returns_405_when_endpoint_lacks_action
    assert_equal 405, client("contexts").delete("/sales/create-quote").status
  end

  def test_feature_folders_do_not_appear_in_namespace
    client("contexts")

    assert defined?(Sales::CreateQuote::Endpoint)
  end

  def test_rejects_endpoint_without_declared_actions
    error = assert_raises(Usuba::NoActionsError) { client("undeclared") }

    assert_includes error.message, "Legacy::Endpoint"
  end

  private

  def client(dir)
    Rack::MockRequest.new(Usuba::App.new(slices: File.join(FIXTURES, dir)))
  end
end
