require "rack/test"

module RackTestHelper
  include Rack::Test::Methods

  def app
    @app ||= Rack::Builder.new do
      use Middleware::ErrorHandler
      run OperationsRoutes
    end.to_app
  end

  def post_json(path, payload)
    post path, JSON.generate(payload), "CONTENT_TYPE" => "application/json"
  end

  def json_body
    JSON.parse(last_response.body, symbolize_names: true)
  end
end

RSpec.configure do |config|
  config.include RackTestHelper
end
