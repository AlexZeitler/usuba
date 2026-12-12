# frozen_string_literal: true

module Sales
  module ListQuotes
    # One row of the quote list.
    class Quote < ActiveRecord::Base
      self.table_name = "sales_quotes"
    end

    # Keeps the quote list up to date.
    class Projection
      def self.subscribes_to = [CreateQuote::QuoteCreated]

      def reset
        Quote.delete_all
      end

      def call(event)
        Quote.create!(quote_id: event.quote_id, customer: event.customer, amount: event.amount)
      end
    end

    # Shows all quotes.
    class Endpoint
      include Usuba::Endpoint

      get def list_quotes(_env, csrf_token:, principal: nil)
        render(title: "Quotes", quotes: Quote.order(:created_at), principal:, csrf_token:)
      end
    end
  end
end
