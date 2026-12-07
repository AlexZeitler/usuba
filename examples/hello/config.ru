# frozen_string_literal: true

require "kerf"

app = Kerf::App.new
app.get("/", ->(_env) { [200, { "content-type" => "text/plain" }, ["Hello from Kerf"]] })

run app
