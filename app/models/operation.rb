# frozen_string_literal: true

class Operation < Sequel::Model
  plugin :validation_helpers

  many_to_one :user

  AMOUNTS = [:check_summ, :discount, :discount_percent,
    :cashback, :cashback_percent, :allowed_write_off].freeze

  def validate
    super

    validates_presence(AMOUNTS + [:user_id])
    validates_operator(:>=, 0, AMOUNTS + [:write_off], allow_nil: true)
    validates_includes([true, false], :done, allow_nil: true)

    # Списать можно не больше, чем доступно к списанию по операции.
    if write_off && allowed_write_off && write_off > allowed_write_off
      errors.add(:write_off, "не может превышать allowed_write_off")
    end
  end
end
