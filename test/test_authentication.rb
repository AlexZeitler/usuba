# frozen_string_literal: true

require "test_helper"
require "rack/mock"

class TestAuthentication < Minitest::Test
  SLICES = File.expand_path("fixtures/authentication", __dir__)
  ALICE = Usuba::Principal.new(id: "u-1", email: "alice@example.com")

  # Stands in for Warden's proxy so sign-in can be tested without a session cookie.
  FakeWarden = Struct.new(:user) do
    def set_user(user, _options = {}) = self.user = user
    def logout = self.user = nil
  end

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

  def test_sign_in_sets_user_and_renews_session
    warden = FakeWarden.new
    env = { "warden" => warden, "rack.session.options" => {} }

    Usuba::Authentication.new(env).sign_in(ALICE)

    assert_equal ALICE, warden.user
    assert env["rack.session.options"][:renew]
  end

  def test_sign_out_clears_user
    warden = FakeWarden.new(ALICE)

    Usuba::Authentication.new("warden" => warden).sign_out

    assert_nil warden.user
  end

  def test_principal_survives_json_session_round_trip
    serializer = Warden::SessionSerializer.new({})
    stored = JSON.parse(JSON.generate(serializer.serialize(ALICE)))

    assert_equal ALICE, serializer.deserialize(stored)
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
