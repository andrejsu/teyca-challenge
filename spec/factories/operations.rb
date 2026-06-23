# frozen_string_literal: true

FactoryBot.define do
  factory :operation do
    to_create(&:save)

    cashback { 100 }
    cashback_percent { 10 }
    discount { 50 }
    discount_percent { 5 }
    allowed_write_off { 100 }
    write_off { nil }
    check_summ { 1000 }
    done { false }

    association :user, factory: :user
  end
end
