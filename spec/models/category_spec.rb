require "rails_helper"

RSpec.describe Category, type: :model do
  describe "associations" do
    it { expect(described_class.reflect_on_association(:jobs).macro).to eq(:has_many) }
  end

  it "persists a category with its name and internal name" do
    category = described_class.create!(name: "Product", internal_name: "product")

    expect(described_class.find(category.id)).to have_attributes(name: "Product", internal_name: "product")
  end
end
