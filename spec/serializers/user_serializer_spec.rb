# frozen_string_literal: true

RSpec.describe UserSerializer do
  let(:template) { create :bronze_template }
  let(:user) { create :user, name: "Иван", bonus: 10000.5, template: }

  it "сериализует пользователя с числовым балансом" do
    hash = JSON.parse(described_class.new(user).serialize, symbolize_names: true)
    expect(hash).to eq(id: user.id, template_id: template.id, name: "Иван", bonus: 10000.5)
  end
end
