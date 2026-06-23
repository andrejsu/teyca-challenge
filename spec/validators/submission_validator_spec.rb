# frozen_string_literal: true

RSpec.describe SubmissionValidator do
  it "валиден с user.id, operation_id и write_off" do
    params = {user: {id: 1}, operation_id: 5, write_off: 0}
    expect(described_class.new(params)).to be_valid
  end

  it "требует user.id" do
    validator = described_class.new(operation_id: 5, write_off: 0)
    expect(validator).not_to be_valid
    expect(validator.errors).to include(a_string_matching(/user\.id/))
  end

  it "требует operation_id и write_off" do
    validator = described_class.new(user: {id: 1})
    validator.valid?
    expect(validator.errors).to include(a_string_matching(/operation_id/))
    expect(validator.errors).to include(a_string_matching(/write_off/))
  end
end
