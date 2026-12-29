require "rails_helper"

RSpec.describe UserSkill, type: :model do
  it { expect(described_class.reflect_on_association(:skill).macro).to eq(:belongs_to) }
  it { expect(described_class.reflect_on_association(:user).macro).to eq(:belongs_to) }

  it "prevents a user from adding the same skill twice" do
    user = create(:user, :candidate)
    skill = create(:skill)
    create(:user_skill, user: user, skill: skill)

    duplicate = build(:user_skill, user: user, skill: skill)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors.of_kind?(:skill_id, :taken)).to be(true)
  end
end
