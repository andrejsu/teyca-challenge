# frozen_string_literal: true

FactoryBot.define do
  to_create(&:save)

  factory :user do
    sequence(:name) { |n| "User #{n}" }
    bonus { 10000 }
    association :template, factory: :template
  end
end
