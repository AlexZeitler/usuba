# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestAuthentication < Minitest::Test
  SLICES = File.expand_path("fixtures/authentication", __dir__)
  ALICE = Usuba::Principal.new(id: "u-1", email: "alice@example.com")

  def test_optional_principal_is_nil_for_guests
    assert_equal "Hello guest", request("GET").body
  end

  def test_optional_principal_is_injected_when_signed_in
    assert_equal "Hello alice@example.com", request("GET", principal: ALICE).body
  end

  def test_required_principal_redirects_guests_to_sign_in
    response = request("POST")

    assert_equal 303, response.status
    assert_equal "/sign-in", response.location
  end

  def test_required_principal_is_injected_when_signed_in
    assert_equal "Posted as u-1", request("POST", principal: ALICE).body
  end

  def test_injects_csrf_token_stored_in_session
    session = {}
    response = Rack::MockRequest.new(Usuba::App.new(slices: SLICES)).put("/dashboard", "rack.session" => session)

    refute_empty response.body
    assert session.key?(:csrf)
  end

  private

  def request(method, principal: nil)
    Rack::MockRequest.new(stack(principal)).request(method, "/dashboard", "rack.session" => {})
  end

  def stack(principal)
    usuba = Usuba::App.new(slices: SLICES)
    Rack::Builder.new do
      use(Warden::Manager) { |manager| Usuba::Authentication.configure(manager, sign_in_path: "/sign-in") }
      run lambda { |env|
        env["warden"].set_user(principal, store: false) if principal
        usuba.call(env)
      }
    end
  end
end
