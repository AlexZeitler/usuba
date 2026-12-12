# frozen_string_literal: true

require "securerandom"
require "uri"

module Identity
  module Register
    Email = Usuba::Types::String
            .constrained(format: URI::MailTo::EMAIL_REGEXP)
            .constructor { |value| value.to_s.strip.downcase }

    # Input for registering a user.
    class Command < Usuba::Command
      attribute :user_id, Usuba::Types::String
      attribute :email, Email
      attribute :password, Usuba::Types::String.constrained(min_size: 12)
    end

    # Recorded when a user has registered. Holds the bcrypt digest, never the password.
    class UserRegistered < Usuba::Event
      attribute :user_id, Usuba::Types::String
      attribute :email, Usuba::Types::String
      attribute :password_digest, Usuba::Types::String
    end

    # Claims the email address and records the user.
    class Handler
      def call(command, event_store:, hash_password:)
        digest = hash_password.call(command.password)
        event_store.publish(
          UserRegistered.new(data: { user_id: command.user_id, email: command.email, password_digest: digest }),
          stream_name: "IdentityEmail$#{command.email}",
          expected_version: :none
        )
      end
    end

    # Shows and submits the registration form.
    class Endpoint
      include Usuba::Endpoint

      get def register(_env, csrf_token:)
        form(csrf_token:)
      end

      post def submit_register_form(env, event_store:, hash_password:, csrf_token:)
        result = Command.validate(Rack::Request.new(env).POST.merge("user_id" => SecureRandom.uuid))
        return invalid(result.errors, result.values, csrf_token:) if result.failure?

        Handler.new.call(result.command, event_store:, hash_password:)
        [303, { "location" => "/identity/sign-in" }, []]
      rescue RubyEventStore::WrongExpectedEventVersion
        invalid({ email: I18n.t("identity.register.taken") }, result.values, csrf_token:)
      end

      private

      def invalid(errors, values, csrf_token:)
        form(csrf_token:, status: 422, errors:, values: values.except(:password))
      end

      def form(csrf_token:, status: 200, errors: {}, values: {})
        render(status:, title: "Register", csrf_token:, errors:, values:)
      end
    end
  end
end
