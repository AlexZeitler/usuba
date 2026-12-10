# frozen_string_literal: true

class CreateSalesQuotes < ActiveRecord::Migration[8.1]
  def change
    create_table :sales_quotes do |t|
      t.string :quote_id, null: false, index: { unique: true }
      t.string :customer, null: false
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.timestamps
    end
  end
end
