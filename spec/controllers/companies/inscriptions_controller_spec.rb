require "rails_helper"

RSpec.describe "Candidate job applications", type: :request do
  describe "POST /candidates/jobs/:job_id/inscriptions" do
    let(:company) { create(:user, user_type: UserType.find_or_create_by!(internal_name: "company") { |type| type.name = "Company" }) }
    let(:candidate) { create(:user, user_type: UserType.find_or_create_by!(internal_name: "candidate") { |type| type.name = "Candidate" }) }
    let(:job) { create(:job, user: company) }

    before { sign_in candidate }

    it "creates an application and redirects to the public job page" do
      expect do
        post "/candidates/jobs/#{job.id}/inscriptions"
      end.to change(Inscription, :count).by(1)

      expect(response).to redirect_to(job_path(job))
    end

    it "does not create a duplicate application" do
      create(:inscription, user: candidate, job: job)

      expect do
        post "/candidates/jobs/#{job.id}/inscriptions"
      end.not_to change(Inscription, :count)
    end
  end

  describe "candidate-only pages" do
    it "requires authentication" do
      get "/candidates/inscriptions"

      expect(response).to be_redirect
    end

    it "rejects a signed-in company user" do
      sign_in create(:user, :company)

      get "/candidates/inscriptions"

      expect(response).to redirect_to(root_path)
    end
  end
end
