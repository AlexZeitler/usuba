# frozen_string_literal: true

class CreateSalesQuoteConfirmationTodos < ActiveRecord::Migration[8.1]
  def change
    create_table :sales_quote_confirmation_todos do |t|
      t.string :quote_id, null: false, index: { unique: true }
      t.string :customer, null: false
      t.timestamps
    end
  end
end
