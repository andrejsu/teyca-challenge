# frozen_string_literal: true

class ConfirmOperation
  def self.call(params)
    new(params).call
  end

  def initialize(params)
    @params = params
    @operation_id = params[:operation_id]
  end

  def call
    SubmissionValidator.new(@params).validate!

    operation = Operation[@operation_id]
    raise NotFoundError, "Операция не найдена" unless operation
    raise ValidationError, "Операция уже подтверждена" if operation.done

    user = User[@params[:user][:id]]
    raise NotFoundError, "Пользователь не найден" unless user

    write_off = @params[:write_off].to_f
    raise ValidationError, "Списание не может быть отрицательным" if write_off.negative?

    balance = user.bonus
    allowed = operation.allowed_write_off
    max_write_off = [balance, allowed].min

    raise ValidationError, "Списание превышает доступную сумму (#{max_write_off})" if write_off > max_write_off

    to_pay = operation.check_summ - operation.discount - write_off
    new_cashback = recalculate_cashback(operation, allowed, write_off)
    new_cashback_percent = percent(new_cashback, to_pay)

    DB.transaction do
      operation.update(
        write_off:,
        cashback: new_cashback,
        cashback_percent: new_cashback_percent,
        done: true,
        check_summ: to_pay
      )
      user.update(bonus: balance - write_off + new_cashback)
    end

    operation
  end

  private

  def recalculate_cashback(operation, allowed, write_off)
    return 0 if allowed.zero?

    (operation.cashback * (allowed - write_off) / allowed.to_f).round(2)
  end

  def percent(part, whole)
    whole.zero? ? 0.0 : (part.to_f / whole * 100).round(2)
  end
end
