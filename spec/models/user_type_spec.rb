require "rails_helper"

RSpec.describe UserType, type: :model do
  it { expect(described_class.reflect_on_association(:users).macro).to eq(:has_many) }

  it "requires an internal name and display name" do
    user_type = described_class.new

    expect(user_type).not_to be_valid
    expect(user_type.errors.of_kind?(:internal_name, :blank)).to be(true)
    expect(user_type.errors.of_kind?(:name, :blank)).to be(true)
  end

  it "requires internal names to be unique" do
    create(:user_type, internal_name: "candidate", name: "Candidate")
    duplicate = build(:user_type, internal_name: "candidate", name: "Candidate")

    expect(duplicate).not_to be_valid
    expect(duplicate.errors.of_kind?(:internal_name, :taken)).to be(true)
  end
end
