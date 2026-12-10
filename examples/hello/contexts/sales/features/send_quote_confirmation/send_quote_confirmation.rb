# frozen_string_literal: true

module Sales
  module SendQuoteConfirmation
    # A quote that still needs a confirmation.
    class Todo < ActiveRecord::Base
      self.table_name = "sales_quote_confirmation_todos"
    end

    # Input for sending a confirmation.
    class Command < Usuba::Command
      attribute :quote_id, Usuba::Types::String
      attribute :customer, Usuba::Types::String
    end

    # Recorded when the confirmation has been sent.
    class ConfirmationSent < Usuba::Event
      attribute :quote_id, Usuba::Types::String
    end

    # Sends the confirmation and records it.
    class Handler
      def call(command, event_store:)
        puts "Sending quote confirmation to #{command.customer}"
        event_store.publish(
          ConfirmationSent.new(data: { quote_id: command.quote_id }),
          stream_name: "QuoteConfirmation$#{command.quote_id}",
          expected_version: :none
        )
      end
    end

    # Keeps the todo list of unconfirmed quotes.
    class Projection
      def self.subscribes_to = [CreateQuote::QuoteCreated, ConfirmationSent]

      def reset
        Todo.delete_all
      end

      def call(event)
        case event
        when CreateQuote::QuoteCreated then Todo.create!(quote_id: event.quote_id, customer: event.customer)
        when ConfirmationSent then Todo.where(quote_id: event.quote_id).delete_all
        end
      end
    end

    # Confirms every quote on the todo list.
    class Processor
      def todos = Todo.all

      def call(todo, event_store:)
        Handler.new.call(Command.new(quote_id: todo.quote_id, customer: todo.customer), event_store:)
      end
    end
  end
end
