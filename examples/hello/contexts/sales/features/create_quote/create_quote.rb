# frozen_string_literal: true

require "securerandom"

module Sales
  module CreateQuote
    # Input for creating a quote.
    class Command < Usuba::Command
      attribute :quote_id, Usuba::Types::String
      attribute :customer, Usuba::Types::String.constrained(filled: true)
      attribute :amount, Usuba::Types::Coercible::Decimal.constrained(gt: 0)
    end

    # Recorded when a quote has been created.
    class QuoteCreated < Usuba::Event
      attribute :quote_id, Usuba::Types::String
      attribute :customer, Usuba::Types::String
      attribute :amount, Usuba::Types::Coercible::Decimal
    end

    # Records a new quote in its own stream.
    class Handler
      def call(command, event_store:)
        event_store.publish(
          QuoteCreated.new(data: command.to_h),
          stream_name: "Quote$#{command.quote_id}",
          expected_version: :none
        )
      end
    end

    # HTTP entry point of the slice.
    class Endpoint
      include Usuba::Endpoint

      get def create_quote(_env, csrf_token:, principal:)
        form(csrf_token:)
      end

      post def submit_create_quote_form(env, event_store:, csrf_token:, principal:)
        result = Command.validate(Rack::Request.new(env).POST.merge("quote_id" => SecureRandom.uuid))
        return form(csrf_token:, status: 422, errors: result.errors, values: result.values) if result.failure?

        Handler.new.call(result.command, event_store:)
        [303, { "location" => "/sales/list-quotes" }, []]
      end

      private

      def form(csrf_token:, status: 200, errors: {}, values: {})
        render(status:, title: "New quote", csrf_token:, errors:, values:)
      end
    end
  end
end
