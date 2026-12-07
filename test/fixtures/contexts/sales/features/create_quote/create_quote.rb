# frozen_string_literal: true

module Sales
  module CreateQuote
    # Shows the form for a new quote.
    class Endpoint
      def self.route = ["GET", "/quotes/new"]

      def call(_env)
        [200, { "content-type" => "text/plain" }, ["New quote"]]
      end
    end
  end
end
