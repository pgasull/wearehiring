require "rails_helper"

RSpec.describe JobSkill, type: :model do
  describe "associations" do
    it { expect(described_class.reflect_on_association(:job).macro).to eq(:belongs_to) }
    it { expect(described_class.reflect_on_association(:skill).macro).to eq(:belongs_to) }
  end

  describe "validations" do
    it "prevents the same skill being attached to a job twice" do
      job = create(:job)
      skill = create(:skill)
      create(:job_skill, job: job, skill: skill)

      duplicate = build(:job_skill, job: job, skill: skill)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors.of_kind?(:skill_id, :taken)).to be(true)
    end
  end
end
