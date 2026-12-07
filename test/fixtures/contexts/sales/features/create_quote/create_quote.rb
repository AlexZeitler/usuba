# frozen_string_literal: true

module Sales
  module CreateQuote
    # Shows the form for a new quote.
    class Endpoint
      include Usuba::Rendering

      def self.route = ["GET", "/quotes/new"]

      def call(_env)
        render(title: "New quote")
      end
    end
  end
end
