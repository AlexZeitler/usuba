# frozen_string_literal: true

module Sales
  module ListQuotes
    # One row of the quote list.
    Quote = Data.define(:quote_id, :customer, :amount)

    # Shows all quotes.
    class Endpoint
      include Usuba::Rendering

      def get(_env, event_store:)
        quotes = event_store.read.of_type(CreateQuote::QuoteCreated).to_a.map do |event|
          Quote.new(quote_id: event.quote_id, customer: event.customer, amount: event.amount)
        end
        render(title: "Quotes", quotes:)
      end
    end
  end
end
