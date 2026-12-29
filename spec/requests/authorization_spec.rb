require "rails_helper"

RSpec.describe "Role-based access", type: :request do
  describe "company area" do
    it "requires authentication" do
      get "/companies/jobs"

      expect(response).to be_redirect
    end

    it "rejects a candidate" do
      sign_in create(:user, user_type: UserType.find_or_create_by!(internal_name: "candidate") { |type| type.name = "Candidate" })

      get "/companies/jobs"

      expect(response).to redirect_to(root_path)
    end
  end

  describe "admin area" do
    it "requires authentication" do
      get "/admins/jobs"

      expect(response).to be_redirect
    end

    it "rejects a company user" do
      sign_in create(:user, user_type: UserType.find_or_create_by!(internal_name: "company") { |type| type.name = "Company" })

      get "/admins/jobs"

      expect(response).to redirect_to(root_path)
    end
  end

  describe "candidate area" do
    it "requires authentication" do
      get "/candidates/inscriptions"

      expect(response).to be_redirect
    end

    it "rejects a company user" do
      sign_in create(:user, user_type: UserType.find_or_create_by!(internal_name: "company") { |type| type.name = "Company" })

      get "/candidates/inscriptions"

      expect(response).to redirect_to(root_path)
    end
  end
end
