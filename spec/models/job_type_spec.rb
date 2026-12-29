require "rails_helper"

RSpec.describe JobType, type: :model do
  it { expect(described_class.reflect_on_association(:jobs).macro).to eq(:has_many) }

  it "persists its display and internal names" do
    job_type = described_class.create!(name: "Full-time", internal_name: "full_time")

    expect(described_class.find(job_type.id)).to have_attributes(name: "Full-time", internal_name: "full_time")
  end
end
