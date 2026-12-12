# frozen_string_literal: true

require "bcrypt"

{
  hash_password: ->(password) { BCrypt::Password.create(password).to_s }
}
