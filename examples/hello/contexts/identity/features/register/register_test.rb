# frozen_string_literal: true

require "test_helper"

module Identity
  module Register
    class HandlerTest < Minitest::Test
      include Usuba::Testing

      HASH = ->(password) { "hashed:#{password}" }
      PASSWORD = "correct horse battery"

      def test_records_user_with_normalized_email_and_hashed_password
        spec(Handler.new, hash_password: HASH)
          .when(Command.new(user_id: "u-1", email: " Alice@Example.com ", password: PASSWORD))
          .then(UserRegistered.new(data: { user_id: "u-1", email: "alice@example.com",
                                           password_digest: "hashed:#{PASSWORD}" }))
      end

      def test_rejects_email_that_is_already_registered
        spec(Handler.new, hash_password: HASH)
          .given("IdentityEmail$alice@example.com",
                 UserRegistered.new(data: { user_id: "u-1", email: "alice@example.com", password_digest: "x" }))
          .when(Command.new(user_id: "u-2", email: "alice@example.com", password: PASSWORD))
          .then_raises(RubyEventStore::WrongExpectedEventVersion)
      end
    end
  end
end
