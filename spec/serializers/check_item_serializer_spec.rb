# frozen_string_literal: true

RSpec.describe CheckItemSerializer do
  it "сериализует позицию со всеми полями" do
    position = CheckItem.new({id: 3, price: 40, quantity: 1}, Product[3], Template[1])
    hash = JSON.parse(described_class.new(position).serialize, symbolize_names: true)

    expect(hash).to eq(
      id: 3, price: 40, quantity: 1,
      type: "discount", value: 15,
      description: "Дополнительная скидка 15%",
      discount_percent: 15, discount_value: 6
    )
  end

  it "сериализует коллекцию позиций в массив" do
    positions = [
      CheckItem.new({id: 1, price: 10, quantity: 1}, nil, Template[1]),
      CheckItem.new({id: 4, price: 150, quantity: 2}, Product[4], Template[1])
    ]
    array = JSON.parse(described_class.new(positions).serialize, symbolize_names: true)

    expect(array.size).to eq(2)
    expect(array.first[:type]).to be_nil
    expect(array.last[:description]).to eq("Товар не участвует в программе лояльности")
  end
end
