require "rails_helper"

RSpec.describe Tagging, type: :model do
  it { expect(described_class.reflect_on_association(:job).macro).to eq(:belongs_to) }
  it { expect(described_class.reflect_on_association(:tag).macro).to eq(:belongs_to) }

  it "connects a tag to a job" do
    job = create(:job)
    tag = create(:tag, name: "remote")
    tagging = create(:tagging, job: job, tag: tag)

    expect(tagging.reload.job).to eq(job)
    expect(tagging.tag).to eq(tag)
  end
end
