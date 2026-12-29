require "rails_helper"

RSpec.describe Users::UserScopes do
  describe ".search_users" do
    it "searches profile fields and associated skill names" do
      user = create(:user, :candidate, name: "Alex", current_position: "Backend Engineer")
      skill = create(:skill, name: "Ruby")
      create(:user_skill, user: user, skill: skill)
      other_user = create(:user, :candidate, name: "Taylor")

      expect(User.search_users("RUBY")).to include(user)
      expect(User.search_users("RUBY")).not_to include(other_user)
    end
  end

  describe ".by_user_type" do
    it "returns users with the requested type" do
      candidate = create(:user, :candidate)
      company = create(:user, :company)

      expect(User.by_user_type(candidate.user_type_id)).to include(candidate)
      expect(User.by_user_type(candidate.user_type_id)).not_to include(company)
    end
  end

  describe ".without_skills" do
    it "returns only users without skill associations" do
      user_without_skills = create(:user, :candidate)
      user_with_skills = create(:user, :candidate)
      create(:user_skill, user: user_with_skills, skill: create(:skill))

      expect(User.without_skills).to include(user_without_skills)
      expect(User.without_skills).not_to include(user_with_skills)
    end
  end
end
