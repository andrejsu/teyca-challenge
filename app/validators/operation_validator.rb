# frozen_string_literal: true

class OperationValidator < BaseValidator
  private

  def validate
    @errors << "user_id обязателен" if @params[:user_id].nil?

    positions = @params[:positions]
    unless positions.is_a?(Array) && !positions.empty?
      @errors << "positions должен быть непустым массивом"
      return
    end

    positions.each_with_index do |position, index|
      %i[id price quantity].each do |key|
        valid = position.is_a?(Hash) && position[key].is_a?(Numeric)
        @errors << "positions[#{index}].#{key} обязателен и должен быть числом" unless valid
      end
    end
  end
end
