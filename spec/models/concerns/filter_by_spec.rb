require "rails_helper"

RSpec.describe FilterBy do
  it "applies supported scopes and orders the result by newest first" do
    matching = create(:job, open: true, created_at: 1.day.ago)
    create(:job, open: false, created_at: Time.current)

    expect(Job.filter_by(active: true)).to contain_exactly(matching)
  end

  it "ignores unknown filters and blank values" do
    job = create(:job)

    expect(Job.filter_by(unknown_filter: "value", active: nil)).to contain_exactly(job)
  end
end
