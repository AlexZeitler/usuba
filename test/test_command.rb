# frozen_string_literal: true

require "test_helper"

module CommandFixtures
  class CreateQuote < Usuba::Command
    attribute :customer, Usuba::Types::String.constrained(filled: true)
    attribute :amount, Usuba::Types::Coercible::Decimal.constrained(gt: 0)
  end

  class CreateOrder < Usuba::Command
    attribute :customer, Usuba::Types::String.constrained(filled: true)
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

  def test_validate_keeps_submitted_values
    result = CreateQuote.validate("customer" => "", "amount" => "abc", "admin" => "true")

    assert_equal({ customer: "", amount: "abc" }, result.values)
  end

  def test_validate_translates_errors
    result = CreateQuote.validate("customer" => "", "amount" => "abc")

    assert_equal "must be filled", result.errors[:customer]
    assert_equal "is invalid", result.errors[:amount]
  end

  def test_validate_reports_missing_attributes
    result = CreateQuote.validate("customer" => "Anthropic")

    assert_equal "is missing", result.errors[:amount]
  end

  def test_validate_interpolates_predicate_arguments
    result = CreateQuote.validate("customer" => "Anthropic", "amount" => "0")

    assert_equal "must be greater than 0", result.errors[:amount]
  end

  def test_validate_translates_errors_to_german
    result = I18n.with_locale(:de) { CreateQuote.validate("customer" => "") }

    assert_equal "muss ausgefüllt sein", result.errors[:customer]
    assert_equal "fehlt", result.errors[:amount]
  end

  def test_validate_prefers_command_specific_message
    I18n.backend.store_translations(
      :en, usuba: { commands: { "command_fixtures/create_order": { customer: { filled: "Please enter a customer" } } } }
    )

    assert_equal "Please enter a customer", CreateOrder.validate("customer" => "").errors[:customer]
  end
end
