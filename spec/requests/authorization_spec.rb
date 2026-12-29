require "rails_helper"

RSpec.describe "Role-based access", type: :request do
  describe "company area" do
    it "requires authentication" do
      get "/companies/jobs"

      expect(response).to redirect_to(new_user_session_path)
    end

    it "rejects a candidate" do
      sign_in create(:user, :candidate)

      get "/companies/jobs"

      expect(response).to redirect_to(root_path)
    end
  end

  describe "admin area" do
    it "requires authentication" do
      get "/admins/jobs"

      expect(response).to redirect_to(new_user_session_path)
    end

    it "rejects a company user" do
      sign_in create(:user, :company)

      get "/admins/jobs"

      expect(response).to redirect_to(root_path)
    end
  end

  describe "candidate area" do
    it "requires authentication" do
      get "/candidates/inscriptions"

      expect(response).to redirect_to(new_user_session_path)
    end

    it "rejects a company user" do
      sign_in create(:user, :company)

      get "/candidates/inscriptions"

      expect(response).to redirect_to(root_path)
    end
  end
end
