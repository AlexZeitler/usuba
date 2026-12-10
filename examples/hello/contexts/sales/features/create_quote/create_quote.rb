# frozen_string_literal: true

require "securerandom"

module Sales
  module CreateQuote
    # Input for creating a quote.
    class Command < Usuba::Command
      attribute :quote_id, Usuba::Types::String
      attribute :customer, Usuba::Types::String
      attribute :amount, Usuba::Types::Coercible::Decimal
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
      include Usuba::Rendering

      def get(_env)
        render(title: "New quote")
      end

      def post(env, event_store:)
        params = Rack::Request.new(env).POST.merge("quote_id" => SecureRandom.uuid)
        command = Command.new(params)
        Handler.new.call(command, event_store:)
        [200, { "content-type" => "text/plain" }, ["Quote #{command.quote_id} created"]]
      end
    end
  end
end
