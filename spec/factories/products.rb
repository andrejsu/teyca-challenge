# frozen_string_literal: true

FactoryBot.define do
  to_create(&:save)

  factory :product do
    sequence(:name) { |n| "Product #{n}" }
    type { nil }
    value { nil }
  end

  trait :with_increased_cashback do
    type { "increased_cashback" }
    value { 10 }
  end

  trait :with_discount do
    type { "discount" }
    value { 15 }
  end

  trait :with_noloyalty do
    type { "noloyalty" }
    value { 0 }
  end
end
