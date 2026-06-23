# frozen_string_literal: true

module Middleware
  class ErrorHandler
    def initialize(app)
      @app = app
    end

    def call(env)
      @app.call(env)
    rescue AppError => e
      json_error(e.http_status, e.message)
    rescue Sequel::NoMatchingRow
      json_error(404, "Не найдено")
    rescue => e
      warn e.full_message
      json_error(500, "Внутренняя ошибка сервера")
    end

    private

    def json_error(status, message)
      body = JSON.generate(status: "error", message: message)
      [status, {"content-type" => "application/json"}, [body]]
    end
  end
end
