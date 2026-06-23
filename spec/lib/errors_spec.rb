# frozen_string_literal: true

RSpec.describe "Domain errors" do
  it "AppError by default returns status 500" do
    expect(AppError.new.http_status).to eq(500)
  end

  it "ValidationError returns status 422" do
    expect(ValidationError.new.http_status).to eq(422)
  end

  it "NotFoundError returns status 404" do
    expect(NotFoundError.new.http_status).to eq(404)
  end
end
