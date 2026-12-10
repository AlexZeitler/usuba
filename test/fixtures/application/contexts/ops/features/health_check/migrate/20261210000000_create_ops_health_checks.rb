# frozen_string_literal: true

class CreateOpsHealthChecks < ActiveRecord::Migration[8.1]
  def change
    create_table :ops_health_checks
  end
end
