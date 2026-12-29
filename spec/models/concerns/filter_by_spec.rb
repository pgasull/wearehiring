require "rails_helper"

RSpec.describe FilterBy do
  it "orders the unfiltered relation by newest first" do
    older = create(:job, created_at: 2.days.ago)
    newer = create(:job, created_at: 1.day.ago)

    expect(Job.filter_by({}).to_a).to eq([newer, older])
  end

  it "ignores unknown filters and blank values" do
    job = create(:job)

    expect(Job.filter_by(unknown_filter: "value", active: nil)).to contain_exactly(job)
  end
end
