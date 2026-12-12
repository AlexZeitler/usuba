# frozen_string_literal: true

require "warden"

module Usuba
  # The signed-in user as slices see it.
  Principal = Data.define(:id, :email)

  # Signs users in and out on top of Warden; slices receive it as `authentication:`.
  class Authentication
    Warden::Manager.serialize_into_session(&:to_h)
    Warden::Manager.serialize_from_session { |data| Principal.new(**data.transform_keys(&:to_sym)) }

    def self.configure(manager, sign_in_path:)
      manager.failure_app = ->(_env) { [303, { "location" => sign_in_path }, []] }
    end

    def initialize(env)
      @env = env
    end

    def sign_in(principal)
      @env["rack.session.options"]&.store(:renew, true)
      warden.set_user(principal)
    end

    def sign_out
      warden.logout
    end

    private

    def warden = @env.fetch("warden")
  end

  # Rack middleware that lets only signed-in users through to the wrapped app.
  class RequireSignIn
    def initialize(app)
      @app = app
    end

    def call(env)
      warden = env.fetch("warden") { raise MissingDependencyError, "RequireSignIn needs the Warden::Manager middleware" }
      throw(:warden) unless warden.authenticated?
      @app.call(env)
    end
  end
end
