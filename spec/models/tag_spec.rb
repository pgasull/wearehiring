require "rails_helper"

RSpec.describe Tag, type: :model do
  it { expect(described_class.reflect_on_association(:taggings).macro).to eq(:has_many) }
  it { expect(described_class.reflect_on_association(:jobs).macro).to eq(:has_many) }

  it "exposes jobs through taggings" do
    tag = create(:tag, name: "remote")
    job = create(:job)
    create(:tagging, tag: tag, job: job)

    expect(tag.jobs).to include(job)
  end
end
