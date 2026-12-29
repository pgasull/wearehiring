require "rails_helper"

RSpec.describe Partner, type: :model do
  it { expect(described_class.reflect_on_association(:jobs).macro).to eq(:has_many) }

  it "exposes jobs associated with the partner" do
    partner = create(:partner)
    job = create(:job, partner: partner)

    expect(partner.jobs).to include(job)
  end
end
