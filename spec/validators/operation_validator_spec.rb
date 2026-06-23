# frozen_string_literal: true

RSpec.describe OperationValidator do
  def errors_for(params)
    validator = described_class.new(params)
    validator.valid?
    validator.errors
  end

  it "валиден с user_id и непустыми позициями" do
    params = {user_id: 1, positions: [{id: 1, price: 10, quantity: 1}]}
    expect(described_class.new(params)).to be_valid
  end

  it "требует user_id" do
    params = {positions: [{id: 1, price: 10, quantity: 1}]}
    expect(errors_for(params)).to include(a_string_matching(/user_id/))
  end

  it "требует непустой массив positions" do
    expect(errors_for(user_id: 1, positions: [])).to include(a_string_matching(/positions/))
    expect(errors_for(user_id: 1, positions: nil)).to include(a_string_matching(/positions/))
  end

  it "требует числовые id/price/quantity в каждой позиции" do
    params = {user_id: 1, positions: [{id: 1, price: "x", quantity: 1}]}
    expect(errors_for(params)).to include(a_string_matching(/positions\[0\]\.price/))
  end

  it "validate! бросает ValidationError" do
    expect { described_class.new(user_id: 1, positions: []).validate! }
      .to raise_error(ValidationError)
  end
end
