# frozen_string_literal: true

require "bcrypt"
require "rack/session"
require "securerandom"
require "usuba"

I18n.default_locale = :de

use Rack::Session::Cookie,
    key: "usuba.session",
    secret: ENV.fetch("SESSION_SECRET") { SecureRandom.hex(64) },
    httponly: true,
    same_site: :lax,
    secure: ENV["RACK_ENV"] == "production"
use Rack::Protection::AuthenticityToken
use Warden::Manager do |manager|
  Usuba::Authentication.configure(manager, sign_in_path: "/identity/sign-in")
end

app = Usuba.application(root: __dir__)

map "/res" do
  use Usuba::RequireSignIn
  run app.event_store_browser
end

map "/" do
  run app
end
