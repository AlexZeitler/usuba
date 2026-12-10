<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/logo-light.svg">
    <img src="assets/logo-light.svg" alt="Usuba" width="240">
  </picture>
</p>

<h1 align="center">Usuba</h1>
Usuba is a vertical slice web framework for Ruby. It is built on Rails components and
[Rails Event Store](https://railseventstore.org) and maps directly to
[Event Modeling](https://eventmodeling.org): every feature is a slice that holds its
endpoint, command, events, handler, view and specification side by side.

Usuba is omakase: routing, rendering, validation, persistence and testing follow
conventions, so a slice contains only what is specific to the feature.

> **Status:** early alpha. APIs will change between releases.

## Installation

```ruby
# Gemfile
gem "puma"
gem "rackup"
gem "sqlite3"
gem "usuba", "0.1.0.alpha3"
```

## Quickstart

A Usuba app groups slices by bounded context:

```
config.ru
Rakefile
contexts/
  sales/
    features/
      create_quote/
        create_quote.rb
        create_quote.html.erb
        create_quote_test.rb
```

`contexts/sales/features/create_quote/create_quote.rb` becomes `Sales::CreateQuote`
and is served at `/sales/create-quote`:

```ruby
module Sales
  module CreateQuote
    class Command < Usuba::Command
      attribute :quote_id, Usuba::Types::String
      attribute :customer, Usuba::Types::String.constrained(filled: true)
      attribute :amount, Usuba::Types::Coercible::Decimal.constrained(gt: 0)
    end

    class QuoteCreated < Usuba::Event
      attribute :quote_id, Usuba::Types::String
      attribute :customer, Usuba::Types::String
      attribute :amount, Usuba::Types::Coercible::Decimal
    end

    class Handler
      def call(command, event_store:)
        event_store.publish(
          QuoteCreated.new(data: command.to_h),
          stream_name: "Quote$#{command.quote_id}",
          expected_version: :none
        )
      end
    end

    class Endpoint
      include Usuba::Rendering

      def get(_env)
        render(errors: {}, values: {})
      end

      def post(env, event_store:)
        params = Rack::Request.new(env).POST.merge("quote_id" => SecureRandom.uuid)
        result = Command.validate(params)
        return render(status: 422, errors: result.errors, values: result.values) if result.failure?

        Handler.new.call(result.command, event_store:)
        [303, { "location" => "/sales/create-quote" }, []]
      end
    end
  end
end
```

The view lives next to the slice in `create_quote.html.erb`:

```erb
<form method="post" action="/sales/create-quote">
  <input name="customer" value="<%= values[:customer] %>">
  <% if errors[:customer] %><p><%= errors[:customer] %></p><% end %>

  <input name="amount" type="number" step="0.01" value="<%= values[:amount] %>">
  <% if errors[:amount] %><p><%= errors[:amount] %></p><% end %>

  <button>Create
