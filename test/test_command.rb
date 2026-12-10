# frozen_string_literal: true

require "test_helper"

module CommandFixtures
  class CreateQuote < Usuba::Command
    attribute :customer, Usuba::Types::String.constrained(filled: true)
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

  def test_validate_returns_command_for_valid_params
    result = CreateQuote.validate("customer" => "Anthropic", "amount" => "10000")

    assert_predicate result, :success?
    assert_equal BigDecimal("10000"), result.command.amount
  end

  def test_validate_collects_errors_per_attribute
    result = CreateQuote.validate("customer" => "", "amount" => "abc")

    assert_predicate result, :failure?
    assert_equal %i[customer amount], result.errors.keys
  end

  def test_validate_reports_missing_attributes
    result = CreateQuote.validate("customer" => "Anthropic")

    assert_equal "is missing", result.errors[:amount]
  end

  def test_validate_keeps_submitted_values
    result = CreateQuote.validate("customer" => "", "amount" => "abc", "admin" => "true")

    assert_equal({ customer: "", amount: "abc" }, result.values)
  end
end
