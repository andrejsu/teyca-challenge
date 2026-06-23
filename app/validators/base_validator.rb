# frozen_string_literal: true

class BaseValidator
  attr_reader :errors

  def initialize(params)
    @params = params || {}
    @errors = []
  end

  def valid?
    @errors = []
    validate
    @errors.empty?
  end

  def validate!
    raise ValidationError, errors.join("; ") unless valid?
  end

  private

  def validate
  end
end
