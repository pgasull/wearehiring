require "rails_helper"

RSpec.describe Level, type: :model do
  it { expect(described_class.reflect_on_association(:jobs).macro).to eq(:has_many) }

  it "persists its display and internal names" do
    level = described_class.create!(name: "Senior", internal_name: "senior")

    expect(described_class.find(level.id)).to have_attributes(name: "Senior", internal_name: "senior")
  end
end
