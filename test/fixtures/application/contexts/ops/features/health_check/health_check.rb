# frozen_string_literal: true

module Ops
  module HealthCheck
    # Reports a translated status and requires an event store.
    class Endpoint
      include Usuba::Endpoint

      get def check_health(_env, event_store:)
        status = event_store ? I18n.t("ops.health_check.ok", locale: :en) : "no event store"
        [200, { "content-type" => "text/plain" }, [status]]
      end
    end
  end
end
