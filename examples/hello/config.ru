# frozen_string_literal: true

require "usuba"

app = Usuba::App.new
app.get("/", ->(_env) { [200, { "content-type" => "text/plain" }, ["Hello from Usuba"]] })

run app
