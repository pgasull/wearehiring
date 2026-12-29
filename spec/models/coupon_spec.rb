require "rails_helper"

RSpec.describe Coupon, type: :model do
  it "persists its name and value" do
    coupon = described_class.create!(name: "WELCOME", value: 15)

    expect(described_class.find(coupon.id)).to have_attributes(name: "WELCOME", value: 15)
  end
end
