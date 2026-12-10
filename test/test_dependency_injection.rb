# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestDependencyInjection < Minitest::Test
  SLICES = File.expand_path("fixtures/injection", __dir__)

  def test_injects_requested_dependency_into_action
    app = Usuba::App.new(slices: SLICES, greeting: "Hi from DI")
    response = Rack::MockRequest.new(app).get("/echo")

    assert_equal 200, response.status
    assert_equal "Hi from DI", response.body
  end

  def test_raises_at_startup_when_dependency_is_missing
    error = assert_raises(Usuba::MissingDependencyError) do
      Usuba::App.new(slices: SLICES)
    end

    assert_includes error.message, "greeting"
  end
end
