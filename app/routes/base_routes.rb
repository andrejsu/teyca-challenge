# frozen_string_literal: true

require "sinatra/base"

class BaseRoutes < Sinatra::Base
  configure do
    set :raise_errors, true
    set :show_exceptions, false
  end

  before { content_type :json }

  helpers do
    def parsed_body
      JSON.parse(request.body.read, symbolize_names: true)
    rescue JSON::ParserError
      raise ValidationError, "Невалидный JSON"
    end
  end
end
