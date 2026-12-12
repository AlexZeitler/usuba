# frozen_string_literal: true

module Identity
  module SignOut
    # Signs the current user out.
    class Endpoint
      include Usuba::Endpoint

      post def sign_out(_env, authentication:)
        authentication.sign_out
        [303, { "location" => "/identity/sign-in" }, []]
      end
    end
  end
end
