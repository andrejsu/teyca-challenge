# frozen_string_literal: true

FactoryBot.define do
  to_create(&:save)

  factory :template do
    sequence(:name) { |n| "Template #{n}" }
    discount { 10 }
    cashback { 10 }
  end

  factory :bronze_template, parent: :template do
    name { "Bronze Template" }
    discount { 0 }
    cashback { 5 }
  end

  factory :silver_template, parent: :template do
    name { "Silver Template" }
    discount { 5 }
    cashback { 5 }
  end

  factory :gold_template, parent: :template do
    name { "Silver Template" }
    discount { 15 }
    cashback { 0 }
  end
end
