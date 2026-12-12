# frozen_string_literal: true

class CreateIdentityCredentials < ActiveRecord::Migration[8.1]
  def change
    create_table :identity_credentials do |t|
      t.string :user_id, null: false, index: { unique: true }
      t.string :email, null: false, index: { unique: true }
      t.string :password_digest, null: false
      t.timestamps
    end
  end
end
