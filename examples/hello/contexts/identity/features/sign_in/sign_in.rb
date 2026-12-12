# frozen_string_literal: true

require "bcrypt"

module Identity
  module SignIn
    # Email and password digest of a registered user.
    class Credential < ActiveRecord::Base
      self.table_name = "identity_credentials"
    end

    # Keeps the credentials up to date.
    class Projection
      def self.subscribes_to = [Register::UserRegistered]

      def reset
        Credential.delete_all
      end

      def call(event)
        Credential.create!(user_id: event.user_id, email: event.email, password_digest: event.password_digest)
      end
    end

    # Shows the sign-in form and signs users in.
    class Endpoint
      include Usuba::Endpoint

      # Checked when the email is unknown, so the response time does not reveal registered addresses.
      DUMMY_DIGEST = BCrypt::Password.create("not a real password")

      get def sign_in(_env, csrf_token:)
        form(csrf_token:)
      end

      post def submit_sign_in_form(env, authentication:, csrf_token:)
        params = Rack::Request.new(env).POST
        credential = Credential.find_by(email: params["email"].to_s.strip.downcase)
        return failed(params, csrf_token:) unless valid?(credential, params["password"].to_s)

        authentication.sign_in(Usuba::Principal.new(id: credential.user_id, email: credential.email))
        [303, { "location" => "/sales/list-quotes" }, []]
      end

      private

      def valid?(credential, password)
        digest = BCrypt::Password.new(credential&.password_digest || DUMMY_DIGEST)
        digest == password && !credential.nil?
      end

      def failed(params, csrf_token:)
        form(csrf_token:, status: 422, error: I18n.t("identity.sign_in.failed"), email: params["email"])
      end

      def form(csrf_token:, status: 200, error: nil, email: nil)
        render(status:, title: "Sign in", csrf_token:, error:, email:)
      end
    end
  end
end
