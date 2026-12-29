require "rails_helper"

RSpec.describe "Admin configuration", type: :request do
  before { sign_in create(:user, user_type: UserType.find_or_create_by!(internal_name: "admin") { |type| type.name = "Admin" }) }

  it "updates a category" do
    category = create(:category, name: "Product")

    patch "/admins/categories/#{category.id}", params: { category: { name: "Product Design" } }

    expect(category.reload.name).to eq("Product Design")
    expect(response).to be_redirect
  end

  it "updates a job type" do
    job_type = create(:job_type, name: "Full-time")

    patch "/admins/job_types/#{job_type.id}", params: { job_type: { name: "Permanent" } }

    expect(job_type.reload.name).to eq("Permanent")
    expect(response).to be_redirect
  end

  it "updates a user type" do
    user_type = create(:user_type, :candidate_type)

    patch "/admins/user_types/#{user_type.id}", params: { user_type: { name: "Talent" } }

    expect(user_type.reload.name).to eq("Talent")
    expect(response).to be_redirect
  end

  it "updates a level" do
    level = create(:level, name: "Junior", internal_name: "junior")

    patch "/admins/levels/#{level.id}", params: { level: { name: "Entry level" } }

    expect(level.reload.name).to eq("Entry level")
    expect(response).to be_redirect
  end

  it "creates a skill" do
    expect do
      post "/admins/skills", params: { skill: { name: "Ruby", internal_name: "ruby" } }
    end.to change(Skill, :count).by(1)

    expect(response).to be_redirect
  end

  it "creates a coupon" do
    expect do
      post "/admins/coupons", params: { coupon: { name: "WELCOME", value: 10 } }
    end.to change(Coupon, :count).by(1)

    expect(response).to be_redirect
  end

  it "creates a partner" do
    expect do
      post "/admins/partners", params: { partner: { name: "Partner", token: "partner-token" } }
    end.to change(Partner, :count).by(1)

    expect(response).to be_redirect
  end

  it "creates a job price" do
    expect do
      post "/admins/job_prices", params: {
        job_price: { name: "Enterprise", internal_name: "enterprise", value: 200, value_with_taxes: 240 }
      }
    end.to change(JobPrice, :count).by(1)

    expect(response).to be_redirect
  end
end
