# frozen_string_literal: true

require "test_helper"

module CommandFixtures
  class CreateQuote < Usuba::Command
    attribute :customer, Usuba::Types::String
    attribute :amount, Usuba::Types::Coercible::Decimal
  end
end

class TestCommand < Minitest::Test
  include CommandFixtures

  def test_coerces_form_params
    command = CreateQuote.new("customer" => "Anthropic", "amount" => "10000")

    assert_equal "Anthropic", command.customer
    assert_equal BigDecimal("10000"), command.amount
  end

  def test_rejects_params_violating_the_schema
    assert_raises(Dry::Struct::Error) { CreateQuote.new("customer" => "Anthropic") }
  end

  def test_ignores_unknown_params
    command = CreateQuote.new("customer" => "Anthropic", "amount" => "1", "admin" => "true")

    assert_equal %i[customer amount], command.to_h.keys
  end
end
