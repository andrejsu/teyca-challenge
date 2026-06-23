# frozen_string_literal: true

class AppError < StandardError
  def http_status = 500
end

class ValidationError < AppError
  def http_status = 422
end

class NotFoundError < AppError
  def http_status = 404
end
