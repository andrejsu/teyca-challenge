# frozen_string_literal: true

RSpec.describe OperationSerializer do
  let(:user) { create :user, name: "Иван", bonus: 10 }
  let(:operation) do
    create(:operation, allowed_write_off: 334, cashback_percent: 5.0, cashback: 16.7,
      discount_percent: 0.94, discount: 6, check_summ: 1200, user:)
  end
  let(:products) { create_list(:product, 3) }
  let(:result) do
    {
      operation:,
      check_items: [
        CheckItem.new({id: products[0].id, price: 100, quantity: 2}, products[0], user.template),
        CheckItem.new({id: products[1].id, price: 100, quantity: 2}, products[1], user.template),
        CheckItem.new({id: products[2].id, price: 100, quantity: 2}, products[2], user.template)
      ]
    }
  end

  subject(:body) { JSON.parse(described_class.call(result), symbolize_names: true) }

  it "формирует ответ с пользователем, суммой и операцией" do
    expect(body[:status]).to eq("ok")
    expect(body[:operation_id]).to eq(operation.id)
    expect(body[:total_cost]).to eq(operation.check_summ)
    expect(body[:user]).to eq(id: user.id, template_id: user.template.id, name: "Иван", bonus: 10)
  end

  it "содержит информацию о бонусах и скидках" do
    expect(body[:bonus_info]).to eq(
      balance: 10,
      allowed_write_off: 334,
      cashback: 16.7,
      cashback_percent: 5.0
    )
    expect(body[:discount_info]).to eq(
      discount: 6,
      discount_percent: 0.94
    )
  end

  it "сериализует массив позиций" do
    expect(body[:positions].size).to eq(3)
    expect(body[:positions].map { |p| p[:id] }).to eq(products.map(&:id))
  end
end
