require "rails_helper"

RSpec.describe Skill, type: :model do
  it { expect(described_class.reflect_on_association(:job_skills).macro).to eq(:has_many) }
  it { expect(described_class.reflect_on_association(:user_skills).macro).to eq(:has_many) }
  it { expect(described_class.reflect_on_association(:jobs).macro).to eq(:has_many) }
  it { expect(described_class.reflect_on_association(:users).macro).to eq(:has_many) }

  it "is shared by jobs and users through join records" do
    skill = create(:skill)
    job = create(:job)
    user = create(:user, :candidate)
    create(:job_skill, job: job, skill: skill)
    create(:user_skill, user: user, skill: skill)

    expect(skill.jobs).to include(job)
    expect(skill.users).to include(user)
  end
end
