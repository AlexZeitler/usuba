# frozen_string_literal: true

require "test_helper"

module EventFixtures
  class QuoteCreated < Usuba::Event
    attribute :quote_id, Usuba::Types::String
    attribute :customer, Usuba::Types::String
    attribute :amount, Usuba::Types::Coercible::Decimal
  end

  class QuoteCreatedWithCurrency < QuoteCreated
    attribute :currency, Usuba::Types::String
  end
end

class TestEvent < Minitest::Test
  include EventFixtures

  def test_coerces_data_according_to_schema
    event = QuoteCreated.new(data: valid_data)

    assert_equal BigDecimal("10000"), event.data[:amount]
  end

  def test_exposes_attributes_as_readers
    event = QuoteCreated.new(data: valid_data)

    assert_equal "Anthropic", event.customer
  end

  def test_accepts_string_keys_as_read_from_the_store
    event = QuoteCreated.new(data: valid_data.transform_keys(&:to_s))

    assert_equal "q-1", event.quote_id
  end

  def test_rejects_data_violating_the_schema
    assert_raises(Dry::Struct::Error) { QuoteCreated.new(data: { customer: "Anthropic" }) }
  end

  def test_inherits_attributes_from_parent_event
    event = QuoteCreatedWithCurrency.new(data: valid_data.merge(currency: "EUR"))

    assert_equal "q-1", event.quote_id
    assert_equal "EUR", event.currency
  end

  private

  def valid_data = { quote_id: "q-1", customer: "Anthropic", amount: "10000" }
end
