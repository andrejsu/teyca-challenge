# frozen_string_literal: true

class SubmissionValidator < BaseValidator
  private

  def validate
    user = @params[:user]
    @errors << "user.id обязателен" unless user.is_a?(Hash) && user[:id]
    @errors << "operation_id обязателен" if @params[:operation_id].nil?
    @errors << "write_off обязателен" if @params[:write_off].nil?
  end
end
