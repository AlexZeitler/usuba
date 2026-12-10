# frozen_string_literal: true

require "test_helper"

module Sales
  module CreateQuote
    class HandlerTest < Minitest::Test
      include Usuba::Testing

      def test_records_quote_created
        spec(Handler.new)
          .when(Command.new(quote_id: "q-1", customer: "Anthropic", amount: "100"))
          .then(QuoteCreated.new(data: { quote_id: "q-1", customer: "Anthropic", amount: "100" }))
      end

      def test_rejects_quote_that_already_exists
        spec(Handler.new)
          .given("Quote$q-1", QuoteCreated.new(data: { quote_id: "q-1", customer: "Anthropic", amount: "100" }))
          .when(Command.new(quote_id: "q-1", customer: "Anthropic", amount: "200"))
          .then_raises(RubyEventStore::WrongExpectedEventVersion)
      end
    end
  end
end
