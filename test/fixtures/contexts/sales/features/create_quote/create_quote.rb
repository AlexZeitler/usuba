# frozen_string_literal: true

module Sales
  module CreateQuote
    # Shows the form for a new quote.
    class Endpoint
      include Usuba::Endpoint

      get def new_quote(_env)
        render(title: "New quote")
      end
    end
  end
end
