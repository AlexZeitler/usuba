# frozen_string_literal: true

module Identity
  module SignOut
    # Signs the current user out.
    class Endpoint
      def post(_env, authentication:)
        authentication.sign_out
        [303, { "location" => "/identity/sign-in" }, []]
      end
    end
  end
end
